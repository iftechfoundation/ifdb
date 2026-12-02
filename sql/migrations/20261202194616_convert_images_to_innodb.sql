-- migrate:up transaction:false
ALTER TABLE IF EXISTS `ifdb_images0`.`images` ENGINE = InnoDB;
ALTER TABLE IF EXISTS `ifdb_images1`.`images` ENGINE = InnoDB;
ALTER TABLE IF EXISTS `ifdb_images2`.`images` ENGINE = InnoDB;
ALTER TABLE IF EXISTS `ifdb_images3`.`images` ENGINE = InnoDB;
ALTER TABLE IF EXISTS `ifdb_images4`.`images` ENGINE = InnoDB;

-- migrate:down transaction:false
ALTER TABLE IF EXISTS `ifdb_images0`.`images` ENGINE = MyISAM;
ALTER TABLE IF EXISTS `ifdb_images1`.`images` ENGINE = MyISAM;
ALTER TABLE IF EXISTS `ifdb_images2`.`images` ENGINE = MyISAM;
ALTER TABLE IF EXISTS `ifdb_images3`.`images` ENGINE = MyISAM;
ALTER TABLE IF EXISTS `ifdb_images4`.`images` ENGINE = MyISAM;
