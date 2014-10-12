create table cms_image (
id int auto_increment,
linkUrl varchar(400) default '',
image mediumblob,
mimetype varchar(50),
primary key(id)
);