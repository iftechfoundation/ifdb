-- migrate:up
ALTER TABLE `games`
  ADD COLUMN IF NOT EXISTS `ai_disclosure` varchar(64) DEFAULT NULL AFTER `forgiveness`,
  ADD COLUMN IF NOT EXISTS `ai_disclosure_notes` varchar(255) DEFAULT NULL AFTER `ai_disclosure`;

-- migrate:down
ALTER TABLE `games`
  DROP COLUMN `ai_disclosure`,
  DROP COLUMN `ai_disclosure_notes`;
