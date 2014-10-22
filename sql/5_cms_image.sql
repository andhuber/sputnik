create table cms_image (
id int auto_increment,
image mediumblob,
mimetype varchar(50),
etag char(16) default null,
modified_time DATETIME NULL,
primary key(id)
);