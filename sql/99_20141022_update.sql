alter table image add column (
etag char(16) default null,
modified_time DATETIME NULL
);

alter table cms_image add column (
etag char(16) default null,
modified_time DATETIME NULL
);


