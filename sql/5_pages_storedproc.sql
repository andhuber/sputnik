-- DROP PROCEDURE IF EXISTS reorder_all_pages;

DELIMITER $$

CREATE PROCEDURE reorder_all_pages() 
BEGIN
	DECLARE position INT;
	DECLARE pid INT;
	DECLARE finished INT default 0;

	DECLARE pages_main CURSOR FOR 
		select page_id from displayorder where order_main > 0 order by order_main ASC;
	DECLARE pages_footer CURSOR FOR 
		select page_id from displayorder where order_footer > 0 order by order_footer ASC;
	DECLARE CONTINUE HANDLER FOR NOT FOUND SET finished = 1;
	
	SET position = 1;
	OPEN pages_main;
	get_id: LOOP
		FETCH pages_main INTO pid;
		IF finished = 1 THEN
			LEAVE get_id;
		END IF;
		UPDATE displayorder SET order_main = position WHERE page_id = pid;
		SET position = position + 1;
	END LOOP get_id;

	CLOSE pages_main;

	SET position = 1;
	OPEN pages_footer;
	get_id2: LOOP
		FETCH pages_footer INTO pid;
		IF finished = 1 THEN
			LEAVE get_id2;
		END IF;
		UPDATE displayorder SET order_footer = position WHERE page_id = pid;
		SET position = position + 1;
	END LOOP get_id2;

	CLOSE pages_footer;

END$$

DELIMITER ;