-- migrate:up
UPDATE `users` SET `acctstatus` = 'B' WHERE `acctstatus` = 'X';

-- migrate:down
