<?php
namespace Api\Repositories;

/** Tables: message_threads, messages */
final class MessageRepository extends Repository
{
    public function findThreadId(int $lessorId, int $tenantId): ?int
    {
        $id = $this->fetchValue(
            'SELECT id FROM message_threads WHERE lessor_id = ? AND tenant_id = ?',
            [$lessorId, $tenantId]
        );
        return $id === false ? null : (int) $id;
    }

    public function createThread(int $lessorId, int $tenantId): int
    {
        return $this->insert(
            'INSERT INTO message_threads (lessor_id, tenant_id) VALUES (?, ?)',
            [$lessorId, $tenantId]
        );
    }

    public function findOrCreateThread(int $lessorId, int $tenantId): int
    {
        return $this->findThreadId($lessorId, $tenantId) ?? $this->createThread($lessorId, $tenantId);
    }

    /** $sender: 'tenant' | 'lessor'  (the only values the messages.sender column allows) */
    public function add(int $threadId, string $sender, string $body, ?string $noticeType = null): int
    {
        if ($noticeType === null) {
            return $this->insert(
                'INSERT INTO messages (thread_id, sender, body) VALUES (?, ?, ?)',
                [$threadId, $sender, $body]
            );
        }
        return $this->insert(
            'INSERT INTO messages (thread_id, sender, notice_type, body) VALUES (?, ?, ?, ?)',
            [$threadId, $sender, $noticeType, $body]
        );
    }

    /**
     * Update an existing progress bubble in-place (matched by body LIKE pattern, or notice_type when $likePattern is null),
     * or insert a new one if none exists yet.
     */
    public function upsertNotice(int $threadId, string $sender, string $noticeType, string $body, ?string $likePattern = null): void
    {
        if ($likePattern !== null) {
            $existingId = $this->fetchValue(
                'SELECT id FROM messages WHERE thread_id = ? AND body LIKE ? ORDER BY id DESC LIMIT 1',
                [$threadId, $likePattern]
            );
        } else {
            $existingId = $this->fetchValue(
                'SELECT id FROM messages WHERE thread_id = ? AND notice_type = ? ORDER BY id DESC LIMIT 1',
                [$threadId, $noticeType]
            );
        }
        if ($existingId !== false && (int) $existingId > 0) {
            $this->execute(
                'UPDATE messages SET sender = ?, notice_type = ?, body = ?, sent_at = NOW() WHERE id = ?',
                [$sender, $noticeType, $body, (int) $existingId]
            );
            return;
        }
        $this->add($threadId, $sender, $body, $noticeType);
    }

    /** Oldest first, like the web chat view. */
    public function listForThread(int $threadId): array
    {
        return $this->fetchAll(
            'SELECT sender, notice_type, body, sent_at FROM messages WHERE thread_id = ? ORDER BY sent_at ASC',
            [$threadId]
        );
    }
}
