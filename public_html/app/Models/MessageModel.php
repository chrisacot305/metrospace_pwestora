<?php
namespace App\Models;

/** Tables: message_threads, messages (lessor ↔ tenant chat) */
class MessageModel extends Model
{
    /** Get (or lazily create) the thread between this lessor and a tenant. */
    public function findOrCreateThread(int $lessorId, int $tenantId): int
    {
        $id = $this->value('SELECT id FROM message_threads WHERE lessor_id = ? AND tenant_id = ?', [$lessorId, $tenantId]);
        if ($id !== false) {
            return (int) $id;
        }
        return $this->insert('INSERT INTO message_threads (lessor_id, tenant_id) VALUES (?, ?)', [$lessorId, $tenantId]);
    }

    /** $noticeType null = normal chat message. */
    public function addFromLessor(int $threadId, string $body, ?string $noticeType = null): void
    {
        if ($noticeType === null) {
            $this->run("INSERT INTO messages (thread_id, sender, body) VALUES (?, 'lessor', ?)", [$threadId, $body]);
        } else {
            $this->run("INSERT INTO messages (thread_id, sender, notice_type, body) VALUES (?, 'lessor', ?, ?)", [$threadId, $noticeType, $body]);
        }
    }

    /**
     * Update an existing progress bubble in-place (matched by body LIKE pattern, or notice_type when $likePattern is null),
     * or insert a new one if none exists yet. Keeps progress updates in a single chat bubble.
     */
    public function upsertNotice(int $threadId, string $sender, string $noticeType, string $body, ?string $likePattern = null): void
    {
        if ($likePattern !== null) {
            $existingId = $this->value(
                'SELECT id FROM messages WHERE thread_id = ? AND body LIKE ? ORDER BY id DESC LIMIT 1',
                [$threadId, $likePattern]
            );
        } else {
            $existingId = $this->value(
                'SELECT id FROM messages WHERE thread_id = ? AND notice_type = ? ORDER BY id DESC LIMIT 1',
                [$threadId, $noticeType]
            );
        }
        if ($existingId !== false && (int) $existingId > 0) {
            $this->run(
                'UPDATE messages SET sender = ?, notice_type = ?, body = ?, sent_at = NOW() WHERE id = ?',
                [$sender, $noticeType, $body, (int) $existingId]
            );
            return;
        }
        $this->run(
            'INSERT INTO messages (thread_id, sender, notice_type, body) VALUES (?, ?, ?, ?)',
            [$threadId, $sender, $noticeType, $body]
        );
    }

    public function conversation(int $lessorId, int $tenantId): array
    {
        return $this->all(
            'SELECT m.* FROM messages m
             JOIN message_threads mt ON mt.id = m.thread_id
             WHERE mt.lessor_id = ? AND mt.tenant_id = ?
             ORDER BY m.sent_at ASC',
            [$lessorId, $tenantId]
        );
    }
}
