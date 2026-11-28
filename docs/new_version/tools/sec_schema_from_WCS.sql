CREATE SCHEMA [sec];
GO
/* ==================== Sequences (8) ==================== */
CREATE SEQUENCE [sec].[AppID] 
 AS [int]
 START WITH 1
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE 
GO
CREATE SEQUENCE [sec].[ManuFavoriteID] 
 AS [int]
 START WITH 1
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE 
GO
CREATE SEQUENCE [sec].[MenuID] 
 AS [int]
 START WITH 1
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE 
GO
CREATE SEQUENCE [sec].[ResourceID] 
 AS [int]
 START WITH 533
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE 
GO
CREATE SEQUENCE [sec].[UserDeviceID] 
 AS [int]
 START WITH 1
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE 
GO
CREATE SEQUENCE [sec].[UserGroupID] 
 AS [int]
 START WITH 1
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE 
GO
CREATE SEQUENCE [sec].[UserLogonID] 
 AS [int]
 START WITH 1
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE 
GO
CREATE SEQUENCE [sec].[UserViewID] 
 AS [int]
 START WITH 1
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE 
GO
/* ==================== Tables (20) ==================== */
-- ---- [sec].[t_activity_log]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_activity_log](
	[log_id] [bigint] IDENTITY(1,1) NOT NULL,
	[user_id] [nvarchar](100) NULL,
	[action_type] [nvarchar](50) NULL,
	[page] [nvarchar](200) NULL,
	[entity] [nvarchar](100) NULL,
	[entity_id] [nvarchar](100) NULL,
	[method] [nvarchar](10) NULL,
	[url] [nvarchar](500) NULL,
	[status_code] [int] NULL,
	[description] [nvarchar](max) NULL,
	[client_ip] [nvarchar](50) NULL,
	[create_date] [datetime] NOT NULL,
	[create_by] [nvarchar](40) NOT NULL,
 CONSTRAINT [PK__t_activi__9E2397E07E49A07E] PRIMARY KEY CLUSTERED 
(
	[log_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
ALTER TABLE [sec].[t_activity_log] ADD  CONSTRAINT [DF_t_activity_log_create_date]  DEFAULT (getdate()) FOR [create_date]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Log ID' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_activity_log', @level2type=N'COLUMN',@level2name=N'log_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The identifier of the user who submitted the request, e.g. employee code or username.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_activity_log', @level2type=N'COLUMN',@level2name=N'user_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Action type' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_activity_log', @level2type=N'COLUMN',@level2name=N'action_type'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Page' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_activity_log', @level2type=N'COLUMN',@level2name=N'page'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Entity' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_activity_log', @level2type=N'COLUMN',@level2name=N'entity'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Entity ID' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_activity_log', @level2type=N'COLUMN',@level2name=N'entity_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Method' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_activity_log', @level2type=N'COLUMN',@level2name=N'method'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Url' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_activity_log', @level2type=N'COLUMN',@level2name=N'url'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Status Code' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_activity_log', @level2type=N'COLUMN',@level2name=N'status_code'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Description' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_activity_log', @level2type=N'COLUMN',@level2name=N'description'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'ClientIp' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_activity_log', @level2type=N'COLUMN',@level2name=N'client_ip'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was created. Defaults to the current server date/time (GETDATE()).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_activity_log', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that created the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_activity_log', @level2type=N'COLUMN',@level2name=N'create_by'
GO

-- ---- [sec].[t_com_application]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_application](
	[app_id] [int] NOT NULL,
	[application_name] [nvarchar](200) NOT NULL,
	[description] [nvarchar](200) NULL,
	[application_of_use] [varchar](200) NOT NULL,
	[application_owner] [nvarchar](200) NULL,
	[application_contact] [nvarchar](200) NULL,
	[application_email] [nvarchar](100) NULL,
	[application_expire] [varchar](200) NOT NULL,
	[license_type] [varchar](40) NOT NULL,
	[license_date] [datetime] NOT NULL,
	[license_update_date] [datetime] NULL,
	[license_key] [varchar](1000) NOT NULL,
	[is_active] [bit] NOT NULL,
	[access_failed_count_limit] [int] NULL,
	[create_by] [nvarchar](40) NOT NULL,
	[create_date] [datetime] NOT NULL,
	[update_date] [datetime] NULL,
	[update_by] [nvarchar](40) NULL,
	[rowversion] [timestamp] NOT NULL,
 CONSTRAINT [PK_t_com_application] PRIMARY KEY CLUSTERED 
(
	[app_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [sec].[t_com_application] ADD  CONSTRAINT [DF_t_com_application_app_id]  DEFAULT (NEXT VALUE FOR [sec].[AppID]) FOR [app_id]
GO
ALTER TABLE [sec].[t_com_application] ADD  CONSTRAINT [DF_t_com_application_is_active]  DEFAULT ((1)) FOR [is_active]
GO
ALTER TABLE [sec].[t_com_application] ADD  CONSTRAINT [DF_t_com_application_access_failed_count]  DEFAULT ((0)) FOR [access_failed_count_limit]
GO
ALTER TABLE [sec].[t_com_application] ADD  CONSTRAINT [DF_t_com_application_create_date]  DEFAULT (getdate()) FOR [create_date]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Application identifier (Int) relating to t_com_application (Int).  ' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'app_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Application name' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'application_name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Description' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'description'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'จำนวน User ที่ใช้ในระบบต่อ application' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'application_of_use'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Owner of Application' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'application_owner'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Contact' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'application_contact'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Email' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'application_email'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'ApplicationExpire' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'application_expire'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'ประเภทของ License (USER-CON, USER-EXP)' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'license_type'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date when the license was issued or became effective.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'license_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date when the license was updated or renewed.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'license_update_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'ไว้สำหรับให้ Client (web, mobile) ส่งเพื่อ Authentication ตอน login และตอน Get Token' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'license_key'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Valid values are:  1 : Active  0 : InActive' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'is_active'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'ใช้กำหนด Fail count ในกรณีที่ป้อน password ไม่ถูกต้อง และ 0 คือไม่ limit ป้อนผิดกี่ครั้งก็ได้' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'access_failed_count_limit'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that created the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'create_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was created. Defaults to the current server date/time (GETDATE()).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was last modified. NULL if the record has never been updated.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'update_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The User ID when this record was last modified. NULL if the record has never been updated.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'update_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Version of the row. This is used for concurrency control and managing updates to the record.  Last system timestamp after change record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_application', @level2type=N'COLUMN',@level2name=N'rowversion'
GO

-- ---- [sec].[t_com_barcode_format]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_barcode_format](
	[tag_id] [bigint] IDENTITY(1,1) NOT NULL,
	[tag_function] [varchar](80) NULL,
	[tag_name] [varchar](50) NULL,
	[tag_sequence] [int] NOT NULL,
	[data_type] [int] NULL,
	[format] [nvarchar](50) NULL,
	[required] [nvarchar](3) NULL,
	[is_active] [nvarchar](3) NOT NULL,
	[create_by] [nvarchar](25) NOT NULL,
	[create_date] [datetime] NOT NULL,
	[update_by] [nvarchar](25) NULL,
	[update_date] [datetime] NULL,
 CONSTRAINT [PK_t_com_barcode_format] PRIMARY KEY CLUSTERED 
(
	[tag_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [sec].[t_com_barcode_format] ADD  CONSTRAINT [DF_t_com_barcood_format_is_active]  DEFAULT (N'YES') FOR [is_active]
GO

-- ---- [sec].[t_com_combobox_item]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_combobox_item](
	[combo_box_id] [int] IDENTITY(1,1) NOT NULL,
	[app_id] [int] NOT NULL,
	[group_name] [varchar](50) NULL,
	[value_member] [varchar](30) NULL,
	[display_member] [nvarchar](200) NULL,
	[value_member1] [varchar](30) NULL,
	[value_member2] [varchar](30) NULL,
	[value_member3] [varchar](30) NULL,
	[description] [nvarchar](200) NULL,
	[display_sequence] [int] NULL,
	[is_active] [bit] NOT NULL,
	[micro_service_name] [varchar](15) NOT NULL,
	[create_by] [nvarchar](40) NOT NULL,
	[create_date] [datetime] NOT NULL,
	[rowversion] [timestamp] NOT NULL,
 CONSTRAINT [PK_t_com_combobox_item] PRIMARY KEY CLUSTERED 
(
	[combo_box_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [sec].[t_com_combobox_item] ADD  CONSTRAINT [DF_t_com_combobox_item_is_active]  DEFAULT ((1)) FOR [is_active]
GO
ALTER TABLE [sec].[t_com_combobox_item] ADD  CONSTRAINT [DF_t_com_ComboBoxItem_CreateDatetime]  DEFAULT (getdate()) FOR [create_date]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Combobox Item ID' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_combobox_item', @level2type=N'COLUMN',@level2name=N'combo_box_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Application identifier (Int) relating to t_com_application (Int).  ' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_combobox_item', @level2type=N'COLUMN',@level2name=N'app_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Group Name' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_combobox_item', @level2type=N'COLUMN',@level2name=N'group_name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Value Member' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_combobox_item', @level2type=N'COLUMN',@level2name=N'value_member'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Display Member' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_combobox_item', @level2type=N'COLUMN',@level2name=N'display_member'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Value Member 1' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_combobox_item', @level2type=N'COLUMN',@level2name=N'value_member1'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Value Member 2' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_combobox_item', @level2type=N'COLUMN',@level2name=N'value_member2'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Value Member 3' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_combobox_item', @level2type=N'COLUMN',@level2name=N'value_member3'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Description' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_combobox_item', @level2type=N'COLUMN',@level2name=N'description'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Displayลำดับ' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_combobox_item', @level2type=N'COLUMN',@level2name=N'display_sequence'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Valid values are:  1 : Active  0 : InActive' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_combobox_item', @level2type=N'COLUMN',@level2name=N'is_active'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'SEC, IMP, TMT โดยจะต้องสร้างตาม schema' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_combobox_item', @level2type=N'COLUMN',@level2name=N'micro_service_name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that created the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_combobox_item', @level2type=N'COLUMN',@level2name=N'create_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was created. Defaults to the current server date/time (GETDATE()).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_combobox_item', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Version of the row. This is used for concurrency control and managing updates to the record.  Last system timestamp after change record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_combobox_item', @level2type=N'COLUMN',@level2name=N'rowversion'
GO

-- ---- [sec].[t_com_email_attachment_file]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_email_attachment_file](
	[attachment_file_id] [int] IDENTITY(1,1) NOT NULL,
	[email_id] [int] NULL,
	[export_type] [varchar](10) NULL,
	[text_file_split] [varchar](1) NULL,
	[sql_command] [ntext] NULL,
	[export_path] [nvarchar](1000) NULL,
	[file_name] [nvarchar](255) NULL,
	[is_add_unique_file_name] [bit] NULL,
	[is_header_at_first_row] [bit] NULL,
	[create_by] [nvarchar](50) NOT NULL,
	[create_date] [datetime] NOT NULL,
	[rowversion] [timestamp] NULL,
 CONSTRAINT [PK_t_com_email_attachment_file] PRIMARY KEY CLUSTERED 
(
	[attachment_file_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Attachment file ID' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_attachment_file', @level2type=N'COLUMN',@level2name=N'attachment_file_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Email ID' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_attachment_file', @level2type=N'COLUMN',@level2name=N'email_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'ประเภทการ Export [Excel, TextFile]' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_attachment_file', @level2type=N'COLUMN',@level2name=N'export_type'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Text file split' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_attachment_file', @level2type=N'COLUMN',@level2name=N'text_file_split'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'SqlCommand' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_attachment_file', @level2type=N'COLUMN',@level2name=N'sql_command'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'ExportPath' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_attachment_file', @level2type=N'COLUMN',@level2name=N'export_path'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'File name' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_attachment_file', @level2type=N'COLUMN',@level2name=N'file_name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Flag add unique file name' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_attachment_file', @level2type=N'COLUMN',@level2name=N'is_add_unique_file_name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Flag to first row is header column' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_attachment_file', @level2type=N'COLUMN',@level2name=N'is_header_at_first_row'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Flag to first row is header column' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_attachment_file', @level2type=N'COLUMN',@level2name=N'create_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was created. Defaults to the current server date/time (GETDATE()).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_attachment_file', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Version of the row. This is used for concurrency control and managing updates to the record.  Last system timestamp after change record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_attachment_file', @level2type=N'COLUMN',@level2name=N'rowversion'
GO

-- ---- [sec].[t_com_email_sending_repository]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_email_sending_repository](
	[email_id] [int] IDENTITY(1,1) NOT NULL,
	[send_status] [varchar](10) NOT NULL,
	[result_message] [ntext] NULL,
	[smtp_server] [varchar](50) NOT NULL,
	[is_smtp_enable_ssl] [bit] NOT NULL,
	[smtp_port] [int] NOT NULL,
	[email_subject] [nvarchar](4000) NOT NULL,
	[email_sender] [varchar](8000) NOT NULL,
	[email_username_sender] [nvarchar](1000) NULL,
	[email_password_encode_sender] [nvarchar](255) NULL,
	[email_to] [ntext] NULL,
	[email_cc] [ntext] NULL,
	[email_attachment_file_path] [ntext] NULL,
	[email_html_body_header] [ntext] NULL,
	[email_title_table_body1] [nvarchar](4000) NULL,
	[email_sql_table_body1] [ntext] NULL,
	[email_title_table_body2] [nvarchar](4000) NULL,
	[email_sql_table_body2] [ntext] NULL,
	[email_html_body_footer] [ntext] NULL,
	[is_call_store_procedure_before] [bit] NULL,
	[is_call_store_procedure_after] [bit] NULL,
	[store_procedure_para0] [nvarchar](4000) NULL,
	[store_procedure_para1] [nvarchar](4000) NULL,
	[store_procedure_para2] [nvarchar](4000) NULL,
	[store_procedure_para3] [nvarchar](4000) NULL,
	[store_procedure_para4] [nvarchar](4000) NULL,
	[store_procedure_para5] [nvarchar](4000) NULL,
	[store_procedure_para6] [nvarchar](4000) NULL,
	[store_procedure_para7] [nvarchar](4000) NULL,
	[store_procedure_para8] [nvarchar](4000) NULL,
	[store_procedure_para9] [nvarchar](4000) NULL,
	[email_table_body1_col_list_merge] [ntext] NULL,
	[email_table_body2_col_list_merge] [ntext] NULL,
	[create_by] [nvarchar](40) NOT NULL,
	[create_date] [datetime] NOT NULL,
	[rowversion] [timestamp] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Email ID' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'email_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Send Status [Pending, Completed, Error]' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'send_status'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Result Message' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'result_message'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'SMTP Server ' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'smtp_server'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Flag of Enable SSL' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'is_smtp_enable_ssl'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'SMTP Port' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'smtp_port'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The subject line of the email message.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'email_subject'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The email address of the sender.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'email_sender'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The username used for authenticating the sender''s email account.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'email_username_sender'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The encoded or encrypted password used for the sender''s email authentication.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'email_password_encode_sender'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The primary recipient email address(es).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'email_to'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The carbon copy (CC) recipient email address(es).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'email_cc'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The file path of the attachment to be included in the email.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'email_attachment_file_path'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The HTML content used as the header section of the email body.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'email_html_body_header'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The title or heading for the first data table displayed in the email body.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'email_title_table_body1'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The SQL query used to generate data for the first table in the email body.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'email_sql_table_body1'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The title or heading for the second data table displayed in the email body.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'email_title_table_body2'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The SQL query used to generate data for the second table in the email body.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'email_sql_table_body2'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The HTML content used as the footer section of the email body.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'email_html_body_footer'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'A flag indicating whether a stored procedure should be executed before sending the email.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'is_call_store_procedure_before'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'A flag indicating whether a stored procedure should be executed after sending the email.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'is_call_store_procedure_after'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'StoreProcedurePara0' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'store_procedure_para0'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'StoreProcedurePara1' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'store_procedure_para1'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'StoreProcedurePara2' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'store_procedure_para2'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'StoreProcedurePara3' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'store_procedure_para3'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'StoreProcedurePara4' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'store_procedure_para4'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'StoreProcedurePara5' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'store_procedure_para5'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'StoreProcedurePara6' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'store_procedure_para6'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'StoreProcedurePara7' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'store_procedure_para7'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'StoreProcedurePara8' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'store_procedure_para8'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'StoreProcedurePara9' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'store_procedure_para9'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that created the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'create_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was created. Defaults to the current server date/time (GETDATE()).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Version of the row. This is used for concurrency control and managing updates to the record.  Last system timestamp after change record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_email_sending_repository', @level2type=N'COLUMN',@level2name=N'rowversion'
GO

-- ---- [sec].[t_com_menu]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_menu](
	[menu_id] [int] NOT NULL,
	[app_id] [int] NULL,
	[platform] [varchar](20) NULL,
	[menu_group] [nvarchar](200) NULL,
	[menu_group_sequence] [int] NULL,
	[parent_menu_id] [int] NULL,
	[menu_name] [nvarchar](200) NULL,
	[menu_sequence] [int] NOT NULL,
	[process] [nvarchar](800) NULL,
	[menu_type] [varchar](20) NULL,
	[resource_id] [int] NULL,
	[is_active] [bit] NOT NULL,
	[create_by] [nvarchar](40) NOT NULL,
	[create_date] [datetime] NOT NULL,
	[update_by] [nvarchar](40) NULL,
	[update_date] [datetime] NULL,
	[rowversion] [timestamp] NOT NULL
) ON [PRIMARY]

GO
ALTER TABLE [sec].[t_com_menu] ADD  CONSTRAINT [DF_t_com_menu_menu_id]  DEFAULT (NEXT VALUE FOR [sec].[MenuID]) FOR [menu_id]
GO
ALTER TABLE [sec].[t_com_menu] ADD  CONSTRAINT [DF_t_com_menu_process]  DEFAULT ('') FOR [process]
GO
ALTER TABLE [sec].[t_com_menu] ADD  CONSTRAINT [DF_t_com_menu_is_active]  DEFAULT ((1)) FOR [is_active]
GO
ALTER TABLE [sec].[t_com_menu] ADD  CONSTRAINT [DF_t_com_menu_test_create_date]  DEFAULT (getdate()) FOR [create_date]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Menu identifier (Int)' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'menu_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Application identifier (Int) relating to t_com_application (Int).
' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'app_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Program plantform : PDA, WEB' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'platform'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Grouping of menu' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'menu_group'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Menu group sequence for sort' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'menu_group_sequence'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The menu id (Int) that is parent for this menu' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'parent_menu_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Menu Name' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'menu_name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Menu sequence for sort' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'menu_sequence'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Execute process after access this menu' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'process'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'ประกอบด้วย FORM (Form ปกติ), USER-VIEW (Form auto แบบ view), Report (Form auto แบบ Report)' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'menu_type'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Resource Master indentifier (Int) relating to table t_com_resource_master. For manage menu language display.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'resource_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Valid values are:
YES : Active
NO : InActive' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'is_active'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that created the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'create_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Date the record was created' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that updated the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'update_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Date the record was updated' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'update_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Last system timestamp after change the record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu', @level2type=N'COLUMN',@level2name=N'rowversion'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The menu table is used to list all the menus, indentifiers and their respective processes' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu'
GO

-- ---- [sec].[t_com_menu_favorite]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_menu_favorite](
	[manu_favorite_id] [int] NOT NULL,
	[menu_id] [int] NOT NULL,
	[user_id] [nvarchar](40) NOT NULL,
	[is_active] [bit] NOT NULL,
	[create_by] [nvarchar](40) NOT NULL,
	[create_date] [datetime] NOT NULL,
	[update_by] [nvarchar](40) NULL,
	[update_date] [datetime] NULL,
	[rowversion] [timestamp] NOT NULL
) ON [PRIMARY]

GO
ALTER TABLE [sec].[t_com_menu_favorite] ADD  CONSTRAINT [DF_t_com_manu_favorite_manu_favorite_id]  DEFAULT (NEXT VALUE FOR [sec].[ManuFavoriteID]) FOR [manu_favorite_id]
GO
ALTER TABLE [sec].[t_com_menu_favorite] ADD  CONSTRAINT [DF_t_com_manu_favorite_menu_id]  DEFAULT (NEXT VALUE FOR [sec].[MenuID]) FOR [menu_id]
GO
ALTER TABLE [sec].[t_com_menu_favorite] ADD  CONSTRAINT [DF_t_com_manu_favorite_is_active]  DEFAULT ((1)) FOR [is_active]
GO
ALTER TABLE [sec].[t_com_menu_favorite] ADD  CONSTRAINT [DF_t_com_manu_favorite_create_date]  DEFAULT (getdate()) FOR [create_date]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Menu Favorite ID' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu_favorite', @level2type=N'COLUMN',@level2name=N'manu_favorite_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Menu identifier (Int)' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu_favorite', @level2type=N'COLUMN',@level2name=N'menu_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The identifier of the user who submitted the request, e.g. employee code or username.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu_favorite', @level2type=N'COLUMN',@level2name=N'user_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Valid values are:  1 : Active  0 : InActive' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu_favorite', @level2type=N'COLUMN',@level2name=N'is_active'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that created the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu_favorite', @level2type=N'COLUMN',@level2name=N'create_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was created. Defaults to the current server date/time (GETDATE()).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu_favorite', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The User ID when this record was last modified. NULL if the record has never been updated.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu_favorite', @level2type=N'COLUMN',@level2name=N'update_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was last modified. NULL if the record has never been updated.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu_favorite', @level2type=N'COLUMN',@level2name=N'update_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Version of the row. This is used for concurrency control and managing updates to the record.  Last system timestamp after change record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_menu_favorite', @level2type=N'COLUMN',@level2name=N'rowversion'
GO

-- ---- [sec].[t_com_process_log]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_process_log](
	[process_id] [int] IDENTITY(1,1) NOT NULL,
	[log_type] [nvarchar](50) NOT NULL,
	[device] [nvarchar](50) NULL,
	[process] [nvarchar](50) NOT NULL,
	[process_datetime] [datetime] NOT NULL,
	[response_code] [nvarchar](50) NULL,
	[response_message] [nvarchar](500) NULL,
	[create_date] [datetime] NOT NULL,
	[create_by] [nvarchar](40) NOT NULL,
	[rowversion] [timestamp] NOT NULL,
 CONSTRAINT [PK_t_com_process_log] PRIMARY KEY CLUSTERED 
(
	[process_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Process ID' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_process_log', @level2type=N'COLUMN',@level2name=N'process_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Process log type' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_process_log', @level2type=N'COLUMN',@level2name=N'log_type'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The device source from which the transaction.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_process_log', @level2type=N'COLUMN',@level2name=N'device'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The name or type of process that handled or generated the transaction.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_process_log', @level2type=N'COLUMN',@level2name=N'process'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date when the transaction or record was processed by the system.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_process_log', @level2type=N'COLUMN',@level2name=N'process_datetime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The code returned by the system or external service indicating the result of the operation (e.g., success, error).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_process_log', @level2type=N'COLUMN',@level2name=N'response_code'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The descriptive message associated with the response code, providing additional details about the result.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_process_log', @level2type=N'COLUMN',@level2name=N'response_message'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was created. Defaults to the current server date/time (GETDATE()).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_process_log', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that created the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_process_log', @level2type=N'COLUMN',@level2name=N'create_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Version of the row. This is used for concurrency control and managing updates to the record.  Last system timestamp after change record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_process_log', @level2type=N'COLUMN',@level2name=N'rowversion'
GO

-- ---- [sec].[t_com_refresh_token]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_refresh_token](
	[token_id] [int] IDENTITY(1,1) NOT NULL,
	[user_id] [nvarchar](40) NOT NULL,
	[access_token] [nvarchar](max) NOT NULL,
	[refresh_token] [nvarchar](max) NOT NULL,
	[access_token_expiry] [datetime] NOT NULL,
	[refresh_token_expiry] [datetime] NOT NULL,
	[is_alive] [bit] NOT NULL,
	[last_alive_time] [datetime] NULL,
	[is_revoked] [bit] NOT NULL,
	[revoked_date] [datetime] NULL,
	[device_info] [nvarchar](200) NULL,
	[ip_address] [varchar](15) NULL,
	[latitude] [float] NULL,
	[longitude] [float] NULL,
	[accuracy] [float] NULL,
	[create_date] [datetime] NOT NULL,
	[rowversion] [timestamp] NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
ALTER TABLE [sec].[t_com_refresh_token] ADD  CONSTRAINT [DF_t_com_refresh_token_is_alive]  DEFAULT ((1)) FOR [is_alive]
GO
ALTER TABLE [sec].[t_com_refresh_token] ADD  CONSTRAINT [DF_t_com_refresh_token_alive_at]  DEFAULT (getdate()) FOR [last_alive_time]
GO
ALTER TABLE [sec].[t_com_refresh_token] ADD  CONSTRAINT [DF_t_com_refresh_token_is_revoked]  DEFAULT ((1)) FOR [is_revoked]
GO
ALTER TABLE [sec].[t_com_refresh_token] ADD  CONSTRAINT [DF_t_com_refresh_token_created_at]  DEFAULT (getdate()) FOR [create_date]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Token ID' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'token_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The identifier of the user who submitted the request, e.g. employee code or username.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'user_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The token used to authenticate and authorize access to protected resources.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'access_token'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The token used to obtain a new access token when the current access token expires.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'refresh_token'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when the access token expires and becomes invalid.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'access_token_expiry'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when the refresh token expires and can no longer be used to request a new access token.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'refresh_token_expiry'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'A flag indicating whether the session or token is currently active and valid.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'is_alive'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The most recent date and time when the session or token was confirmed to be active.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'last_alive_time'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'A flag indicating whether the token has been explicitly revoked and is no longer valid for use.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'is_revoked'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'วันเวลาที่ Revoked แต่ละครั้ง' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'revoked_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The device source from which the transaction.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'device_info'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'IP Address' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'ip_address'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Latitude' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'latitude'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Longitude' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'longitude'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Accuracy' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'accuracy'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'วันที่สร้าง Token หลัง Login' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Version of the row. This is used for concurrency control and managing updates to the record.  Last system timestamp after change record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_refresh_token', @level2type=N'COLUMN',@level2name=N'rowversion'
GO

-- ---- [sec].[t_com_resource]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_resource](
	[resource_id] [int] NOT NULL,
	[app_id] [int] NOT NULL,
	[platform] [varchar](20) NOT NULL,
	[resource_group] [nvarchar](50) NOT NULL,
	[resource_name] [nvarchar](50) NOT NULL,
	[resource_en] [nvarchar](200) NULL,
	[resource_th] [nvarchar](200) NULL,
	[resource_other] [nvarchar](200) NULL,
	[description_en] [nvarchar](200) NULL,
	[description_th] [nvarchar](200) NULL,
	[descrption_other] [nvarchar](200) NULL,
	[is_active] [bit] NOT NULL,
	[micro_service_name] [varchar](15) NOT NULL,
	[create_by] [nvarchar](40) NOT NULL,
	[create_date] [datetime] NOT NULL,
	[rowversion] [timestamp] NOT NULL,
 CONSTRAINT [PK_t_com_resource] PRIMARY KEY CLUSTERED 
(
	[resource_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [sec].[t_com_resource] ADD  CONSTRAINT [DF_t_com_resource_resource_id]  DEFAULT (NEXT VALUE FOR [sec].[ResourceID]) FOR [resource_id]
GO
ALTER TABLE [sec].[t_com_resource] ADD  CONSTRAINT [DF_t_com_resource_is_active]  DEFAULT ((1)) FOR [is_active]
GO
ALTER TABLE [sec].[t_com_resource] ADD  CONSTRAINT [DF_t_com_resource_create_date]  DEFAULT (getdate()) FOR [create_date]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Resource ID' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'resource_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Application identifier (Int) relating to t_com_application (Int).  ' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'app_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Program plantform : PDA, WEB' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'platform'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Resource Group Name' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'resource_group'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Resource Name' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'resource_name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The display value of the resource in English.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'resource_en'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The display value of the resource in Thai.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'resource_th'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The display value of the resource in another language.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'resource_other'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The description of the resource in English.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'description_en'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The description of the resource in Thai.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'description_th'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The description of the resource in another language.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'descrption_other'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Valid values are:  1 : Active  0 : InActive' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'is_active'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'SEC, IMP, TMT โดยจะต้องสร้างตาม schema' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'micro_service_name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that created the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'create_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was created. Defaults to the current server date/time (GETDATE()).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Version of the row. This is used for concurrency control and managing updates to the record.  Last system timestamp after change record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource', @level2type=N'COLUMN',@level2name=N'rowversion'
GO

-- ---- [sec].[t_com_resource_import_temp]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_resource_import_temp](
	[resource_id] [int] IDENTITY(1,1) NOT NULL,
	[resource_group] [nvarchar](50) NOT NULL,
	[resource_name] [nvarchar](50) NOT NULL,
	[resource_en] [nvarchar](200) NULL,
	[resource_th] [nvarchar](200) NULL
) ON [PRIMARY]

GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Resource ID' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource_import_temp', @level2type=N'COLUMN',@level2name=N'resource_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Resource Group Name' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource_import_temp', @level2type=N'COLUMN',@level2name=N'resource_group'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Resource Name' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource_import_temp', @level2type=N'COLUMN',@level2name=N'resource_name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The display value of the resource in English.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource_import_temp', @level2type=N'COLUMN',@level2name=N'resource_en'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The display value of the resource in Thai.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_resource_import_temp', @level2type=N'COLUMN',@level2name=N'resource_th'
GO

-- ---- [sec].[t_com_schedule_job]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_schedule_job](
	[job_id] [int] IDENTITY(1,1) NOT NULL,
	[job_name] [nvarchar](30) NULL,
	[job_descs] [nvarchar](255) NULL,
	[occurs_every] [float] NULL,
	[occurs_unit] [nvarchar](255) NULL,
	[job_type] [nvarchar](255) NULL,
	[command] [ntext] NULL,
	[job_active] [bit] NULL,
	[status] [nvarchar](255) NULL,
	[last_run_status] [nvarchar](255) NULL,
	[last_run_message] [ntext] NULL,
	[last_run] [datetime] NULL,
	[next_run] [datetime] NULL,
	[time_minutes_long_runing_reset_to_pending] [int] NULL,
	[create_by] [nvarchar](50) NOT NULL,
	[create_date] [datetime] NOT NULL,
	[rowversion] [varchar](50) NULL,
 CONSTRAINT [PK_t_com_schedule_job] PRIMARY KEY CLUSTERED 
(
	[job_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Job ID' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'job_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Job Name' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'job_name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Job Description' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'job_descs'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The frequency interval at which an event or process occurs, represented as a numeric value.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'occurs_every'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The unit of time associated with the occurrence frequency (e.g., minutes, hours, days, weeks).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'occurs_unit'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Job Type' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'job_type'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Command' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'command'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Job Active' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'job_active'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Status' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'status'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The status of the most recent execution of the scheduled job [Success, Failed, Pending]' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'last_run_status'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The message or log details from the most recent job execution, typically used for error reporting or additional information.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'last_run_message'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when the scheduled job was last executed.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'last_run'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when the scheduled job is scheduled to run next.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'next_run'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The number of minutes after which a long-running job will be automatically reset to pending status if it exceeds the defined execution time threshold.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'time_minutes_long_runing_reset_to_pending'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that created the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'create_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was created. Defaults to the current server date/time (GETDATE()).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Version of the row. This is used for concurrency control and managing updates to the record.  Last system timestamp after change record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_schedule_job', @level2type=N'COLUMN',@level2name=N'rowversion'
GO

-- ---- [sec].[t_com_user]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_user](
	[user_id] [nvarchar](40) NOT NULL,
	[user_group_id] [int] NOT NULL,
	[first_name] [nvarchar](200) NULL,
	[last_name] [nvarchar](200) NULL,
	[password] [nvarchar](200) NULL,
	[locale_id] [varchar](5) NULL,
	[department] [nvarchar](120) NULL,
	[supervisor] [nvarchar](120) NULL,
	[email_address] [nvarchar](120) NULL,
	[domain] [nvarchar](120) NULL,
	[location] [nvarchar](50) NULL,
	[access_failed_count] [int] NULL,
	[birth_date] [datetime] NULL,
	[image] [text] NULL,
	[is_active] [bit] NOT NULL,
	[create_by] [nvarchar](40) NOT NULL,
	[create_date] [datetime] NOT NULL,
	[update_by] [nvarchar](40) NULL,
	[update_date] [datetime] NULL,
	[rowversion] [timestamp] NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
ALTER TABLE [sec].[t_com_user] ADD  CONSTRAINT [DF_t_com_user_user_group_id]  DEFAULT (NEXT VALUE FOR [sec].[UserGroupID]) FOR [user_group_id]
GO
ALTER TABLE [sec].[t_com_user] ADD  CONSTRAINT [DF_t_com_user_locale_id]  DEFAULT ('en') FOR [locale_id]
GO
ALTER TABLE [sec].[t_com_user] ADD  CONSTRAINT [DF_t_com_user_access_failed_count]  DEFAULT ((0)) FOR [access_failed_count]
GO
ALTER TABLE [sec].[t_com_user] ADD  CONSTRAINT [DF_t_com_user_is_active]  DEFAULT ((1)) FOR [is_active]
GO
ALTER TABLE [sec].[t_com_user] ADD  CONSTRAINT [DF_t_com_user_create_date]  DEFAULT (getdate()) FOR [create_date]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The identifier of the user who submitted the request, e.g. employee code or username.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'user_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User Group identifier (Int)' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'user_group_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Employee first name' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'first_name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Employee last name' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'last_name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Password for login' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'password'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Code Local ประกอบด้วย en, th, other' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'locale_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Department name.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'department'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Employee’s supervisor.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'supervisor'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Employee email' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'email_address'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'This is the name of the user’s Windows NT domain.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'domain'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Location' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'location'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'AccessFailedCount' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'access_failed_count'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Birth Date' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'birth_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Picture' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'image'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Valid values are:  1 : Active  0 : InActive' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'is_active'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that created the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'create_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was created. Defaults to the current server date/time (GETDATE()).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The User ID when this record was last modified. NULL if the record has never been updated.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'update_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was last modified. NULL if the record has never been updated.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'update_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Version of the row. This is used for concurrency control and managing updates to the record.  Last system timestamp after change record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user', @level2type=N'COLUMN',@level2name=N'rowversion'
GO

-- ---- [sec].[t_com_user_device]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_user_device](
	[user_device_id] [int] NOT NULL,
	[app_id] [int] NOT NULL,
	[user_id] [nvarchar](40) NOT NULL,
	[device] [nvarchar](50) NOT NULL,
	[logon_datetime] [datetime] NOT NULL,
	[last_alive_time] [datetime] NULL,
	[logout_datetime] [datetime] NULL,
	[is_active] [bit] NULL,
	[create_by] [nvarchar](40) NULL,
	[create_date] [datetime] NOT NULL,
	[rowversion] [timestamp] NOT NULL,
 CONSTRAINT [PK_t_com_user_device] PRIMARY KEY CLUSTERED 
(
	[user_device_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [sec].[t_com_user_device] ADD  CONSTRAINT [DF_t_com_user_device_tran_id]  DEFAULT (NEXT VALUE FOR [sec].[UserDeviceID]) FOR [user_device_id]
GO
ALTER TABLE [sec].[t_com_user_device] ADD  CONSTRAINT [DF_t_com_user_device_logon_datetime]  DEFAULT (getdate()) FOR [logon_datetime]
GO
ALTER TABLE [sec].[t_com_user_device] ADD  CONSTRAINT [DF_t_com_user_device_is_active]  DEFAULT ((0)) FOR [is_active]
GO
ALTER TABLE [sec].[t_com_user_device] ADD  CONSTRAINT [DF_t_com_user_device_create_date]  DEFAULT (getdate()) FOR [create_date]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User Device ID' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_device', @level2type=N'COLUMN',@level2name=N'user_device_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Application identifier (Int) relating to t_com_application (Int).  ' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_device', @level2type=N'COLUMN',@level2name=N'app_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The identifier of the user who submitted the request, e.g. employee code or username.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_device', @level2type=N'COLUMN',@level2name=N'user_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Device' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_device', @level2type=N'COLUMN',@level2name=N'device'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The exact date and time when a user logged into the system.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_device', @level2type=N'COLUMN',@level2name=N'logon_datetime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Last alive Date and Time' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_device', @level2type=N'COLUMN',@level2name=N'last_alive_time'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Logout Date and Time' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_device', @level2type=N'COLUMN',@level2name=N'logout_datetime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Valid values are:  1 : Active  0 : InActive' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_device', @level2type=N'COLUMN',@level2name=N'is_active'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that created the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_device', @level2type=N'COLUMN',@level2name=N'create_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was created. Defaults to the current server date/time (GETDATE()).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_device', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Version of the row. This is used for concurrency control and managing updates to the record.  Last system timestamp after change record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_device', @level2type=N'COLUMN',@level2name=N'rowversion'
GO

-- ---- [sec].[t_com_user_group]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_user_group](
	[user_group_id] [int] NOT NULL,
	[app_id] [int] NOT NULL,
	[name] [nvarchar](50) NOT NULL,
	[description] [nvarchar](200) NULL,
	[is_active] [bit] NULL,
	[is_send_mail] [bit] NOT NULL,
	[create_by] [nvarchar](40) NOT NULL,
	[create_date] [datetime] NOT NULL,
	[update_by] [nvarchar](40) NULL,
	[update_date] [datetime] NULL,
	[rowversion] [timestamp] NOT NULL,
 CONSTRAINT [PK_t_com_user_group] PRIMARY KEY CLUSTERED 
(
	[user_group_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
 CONSTRAINT [IX_t_com_user_group] UNIQUE NONCLUSTERED 
(
	[name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [sec].[t_com_user_group] ADD  CONSTRAINT [DF_t_com_user_group_user_group_id]  DEFAULT (NEXT VALUE FOR [sec].[UserGroupID]) FOR [user_group_id]
GO
ALTER TABLE [sec].[t_com_user_group] ADD  CONSTRAINT [DF_t_com_user_group_is_active]  DEFAULT ((1)) FOR [is_active]
GO
ALTER TABLE [sec].[t_com_user_group] ADD  CONSTRAINT [DF_t_com_user_group_is_send_mail]  DEFAULT ((1)) FOR [is_send_mail]
GO
ALTER TABLE [sec].[t_com_user_group] ADD  CONSTRAINT [DF_t_com_user_group_create_date]  DEFAULT (getdate()) FOR [create_date]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User Group identifier (Int)' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group', @level2type=N'COLUMN',@level2name=N'user_group_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Application identifier (Int) relating to table :  t_com_application (Int)' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group', @level2type=N'COLUMN',@level2name=N'app_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User Group Name' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group', @level2type=N'COLUMN',@level2name=N'name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Description' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group', @level2type=N'COLUMN',@level2name=N'description'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Valid values are:  1 : Active  0 : InActive' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group', @level2type=N'COLUMN',@level2name=N'is_active'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'IsSendMail' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group', @level2type=N'COLUMN',@level2name=N'is_send_mail'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that created the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group', @level2type=N'COLUMN',@level2name=N'create_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was created. Defaults to the current server date/time (GETDATE()).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The User ID when this record was last modified. NULL if the record has never been updated.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group', @level2type=N'COLUMN',@level2name=N'update_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was last modified. NULL if the record has never been updated.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group', @level2type=N'COLUMN',@level2name=N'update_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Version of the row. This is used for concurrency control and managing updates to the record.  Last system timestamp after change record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group', @level2type=N'COLUMN',@level2name=N'rowversion'
GO

-- ---- [sec].[t_com_user_group_menu]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_user_group_menu](
	[user_group_id] [int] NOT NULL,
	[menu_id] [int] NOT NULL,
	[is_add_view] [bit] NOT NULL,
	[is_edit_view] [bit] NOT NULL,
	[is_delete_view] [bit] NOT NULL,
	[is_view] [bit] NOT NULL,
	[create_by] [nvarchar](40) NOT NULL,
	[create_date] [datetime] NOT NULL,
	[rowversion] [timestamp] NOT NULL,
 CONSTRAINT [PK_t_com_user_group_menu] PRIMARY KEY CLUSTERED 
(
	[user_group_id] ASC,
	[menu_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [sec].[t_com_user_group_menu] ADD  CONSTRAINT [DF_t_com_user_group_menu_is_add_view]  DEFAULT ((1)) FOR [is_add_view]
GO
ALTER TABLE [sec].[t_com_user_group_menu] ADD  CONSTRAINT [DF_t_com_user_group_menu_is_edit_view]  DEFAULT ((1)) FOR [is_edit_view]
GO
ALTER TABLE [sec].[t_com_user_group_menu] ADD  CONSTRAINT [DF_t_com_user_group_menu_is_delete_view]  DEFAULT ((1)) FOR [is_delete_view]
GO
ALTER TABLE [sec].[t_com_user_group_menu] ADD  CONSTRAINT [DF_t_com_user_group_menu_is_view]  DEFAULT ((1)) FOR [is_view]
GO
ALTER TABLE [sec].[t_com_user_group_menu] ADD  CONSTRAINT [DF_t_com_user_group_menu_create_date]  DEFAULT (getdate()) FOR [create_date]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User Group ID (Int) relating to table : t_com_user_group' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group_menu', @level2type=N'COLUMN',@level2name=N'user_group_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Menu ID (Int) from table : t_com_menu
' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group_menu', @level2type=N'COLUMN',@level2name=N'menu_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Valid values are:
YES : Active
NO : InActive' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group_menu', @level2type=N'COLUMN',@level2name=N'is_add_view'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Valid values are:
YES : Active
NO : InActive' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group_menu', @level2type=N'COLUMN',@level2name=N'is_edit_view'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Valid values are:
YES : Active
NO : InActive' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group_menu', @level2type=N'COLUMN',@level2name=N'is_delete_view'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Valid values are:
YES : Active
NO : InActive' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group_menu', @level2type=N'COLUMN',@level2name=N'is_view'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that created the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group_menu', @level2type=N'COLUMN',@level2name=N'create_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Date the record was created' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group_menu', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Last system timestamp after change the record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group_menu', @level2type=N'COLUMN',@level2name=N'rowversion'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Stores relating data between User Group and working function for this Group' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_group_menu'
GO

-- ---- [sec].[t_com_user_logon]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_user_logon](
	[user_logon_id] [int] NOT NULL,
	[app_id] [int] NOT NULL,
	[platform] [varchar](20) NULL,
	[description] [nvarchar](200) NULL,
	[logon_start_datetime] [datetime] NOT NULL,
	[logon_end_datetime] [datetime] NULL,
	[logon_time] [int] NULL,
	[user_id] [nvarchar](40) NOT NULL,
	[device] [nvarchar](100) NOT NULL,
	[create_by] [nvarchar](40) NULL,
	[create_date] [datetime] NOT NULL,
	[rowversion] [timestamp] NOT NULL
) ON [PRIMARY]

GO
ALTER TABLE [sec].[t_com_user_logon] ADD  CONSTRAINT [DF_t_com_user_logon_tran_id]  DEFAULT (NEXT VALUE FOR [sec].[UserLogonID]) FOR [user_logon_id]
GO
ALTER TABLE [sec].[t_com_user_logon] ADD  CONSTRAINT [DF_t_com_user_logon_logon_start_datetime]  DEFAULT (getdate()) FOR [logon_start_datetime]
GO
ALTER TABLE [sec].[t_com_user_logon] ADD  CONSTRAINT [DF_t_com_user_logon_create_date]  DEFAULT (getdate()) FOR [create_date]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User Logon ID' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_logon', @level2type=N'COLUMN',@level2name=N'user_logon_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Application identifier (Int) relating to t_com_application (Int).  ' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_logon', @level2type=N'COLUMN',@level2name=N'app_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Platform' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_logon', @level2type=N'COLUMN',@level2name=N'platform'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Description' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_logon', @level2type=N'COLUMN',@level2name=N'description'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when the user logged into the system (session start).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_logon', @level2type=N'COLUMN',@level2name=N'logon_start_datetime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when the user logged out of the system (session end).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_logon', @level2type=N'COLUMN',@level2name=N'logon_end_datetime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when the user logged out of the system (session end).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_logon', @level2type=N'COLUMN',@level2name=N'logon_time'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The identifier of the user who submitted the request, e.g. employee code or username.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_logon', @level2type=N'COLUMN',@level2name=N'user_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Device' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_logon', @level2type=N'COLUMN',@level2name=N'device'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that created the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_logon', @level2type=N'COLUMN',@level2name=N'create_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was created. Defaults to the current server date/time (GETDATE()).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_logon', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Version of the row. This is used for concurrency control and managing updates to the record.  Last system timestamp after change record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_logon', @level2type=N'COLUMN',@level2name=N'rowversion'
GO

-- ---- [sec].[t_com_user_session_log]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_user_session_log](
	[login_log_id] [int] IDENTITY(1,1) NOT NULL,
	[user_id] [nvarchar](40) NOT NULL,
	[refresh_token] [nvarchar](max) NOT NULL,
	[action] [nvarchar](50) NOT NULL,
	[log_time] [datetime] NOT NULL,
	[device_info] [nvarchar](200) NULL,
	[ip_address] [varchar](15) NOT NULL,
 CONSTRAINT [PK__t_com_us__3213E83F981BF2FE] PRIMARY KEY CLUSTERED 
(
	[login_log_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
ALTER TABLE [sec].[t_com_user_session_log] ADD  CONSTRAINT [DF__t_com_use__log_t__02C769E9]  DEFAULT (getdate()) FOR [log_time]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Login Log ID' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_session_log', @level2type=N'COLUMN',@level2name=N'login_log_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The identifier of the user who submitted the request, e.g. employee code or username.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_session_log', @level2type=N'COLUMN',@level2name=N'user_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'RefreshToken' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_session_log', @level2type=N'COLUMN',@level2name=N'refresh_token'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'New สร้างครั้งแรก, Revoked ต่ออายุ, Expiry เมื่อหมดอายุ' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_session_log', @level2type=N'COLUMN',@level2name=N'action'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'ประวัติเวลา' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_session_log', @level2type=N'COLUMN',@level2name=N'log_time'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'DeviceInfo' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_session_log', @level2type=N'COLUMN',@level2name=N'device_info'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'IP Address' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_user_session_log', @level2type=N'COLUMN',@level2name=N'ip_address'
GO

-- ---- [sec].[t_com_version_control]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sec].[t_com_version_control](
	[version_control_name] [varchar](60) NOT NULL,
	[version_control_code] [varchar](10) NOT NULL,
	[release_date] [nvarchar](50) NOT NULL,
	[app_id] [int] NOT NULL,
	[platform] [varchar](20) NOT NULL,
	[create_by] [nvarchar](40) NOT NULL,
	[create_date] [datetime] NOT NULL,
	[update_by] [nvarchar](40) NULL,
	[update_date] [datetime] NULL,
	[rowversion] [timestamp] NOT NULL
) ON [PRIMARY]

GO
ALTER TABLE [sec].[t_com_version_control] ADD  CONSTRAINT [DF_t_com_version_control_create_date]  DEFAULT (getdate()) FOR [create_date]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'ชื่อเวอร์ชัน Control' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_version_control', @level2type=N'COLUMN',@level2name=N'version_control_name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'รหัสเวอร์ชั่น control' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_version_control', @level2type=N'COLUMN',@level2name=N'version_control_code'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date when the order was officially released for processing.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_version_control', @level2type=N'COLUMN',@level2name=N'release_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Application identifier (Int) relating to t_com_application (Int).  ' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_version_control', @level2type=N'COLUMN',@level2name=N'app_id'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Program plantform : PDA, WEB' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_version_control', @level2type=N'COLUMN',@level2name=N'platform'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'User ID of the person that created the record' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_version_control', @level2type=N'COLUMN',@level2name=N'create_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was created. Defaults to the current server date/time (GETDATE()).' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_version_control', @level2type=N'COLUMN',@level2name=N'create_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The User ID when this record was last modified. NULL if the record has never been updated.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_version_control', @level2type=N'COLUMN',@level2name=N'update_by'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'The date and time when this record was last modified. NULL if the record has never been updated.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_version_control', @level2type=N'COLUMN',@level2name=N'update_date'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Version of the row. This is used for concurrency control and managing updates to the record.  Last system timestamp after change record data.' , @level0type=N'SCHEMA',@level0name=N'sec', @level1type=N'TABLE',@level1name=N't_com_version_control', @level2type=N'COLUMN',@level2name=N'rowversion'
GO

/* ==================== Foreign keys (4) ==================== */
ALTER TABLE [sec].[t_com_user]  WITH CHECK ADD  CONSTRAINT [FK_t_com_user_t_com_user_group] FOREIGN KEY([user_group_id])
REFERENCES [sec].[t_com_user_group] ([user_group_id])
GO
ALTER TABLE [sec].[t_com_user] CHECK CONSTRAINT [FK_t_com_user_t_com_user_group]
GO
ALTER TABLE [sec].[t_com_user_group]  WITH CHECK ADD  CONSTRAINT [FK_t_com_user_group_t_com_application] FOREIGN KEY([app_id])
REFERENCES [sec].[t_com_application] ([app_id])
GO
ALTER TABLE [sec].[t_com_user_group] CHECK CONSTRAINT [FK_t_com_user_group_t_com_application]
GO
/* ==================== Functions (2) ==================== */
-- ---- [sec].[fn_get_user_menu_permission]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [sec].[fn_get_user_menu_permission]
(
    @in_vchUserId VARCHAR(100),
	@in_intMenuId int
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        g.name           AS group_name,
        mu.menu_name,
        m.is_add_view,
        m.is_delete_view,
        m.is_edit_view,
        m.is_view
    FROM sec.t_com_user u
    INNER JOIN sec.t_com_user_group g 
        ON g.user_group_id = u.user_group_id
    INNER JOIN sec.t_com_user_group_menu m 
        ON m.user_group_id = u.user_group_id
    INNER JOIN sec.t_com_menu mu 
        ON mu.menu_id = m.menu_id
    WHERE u.user_id = @in_vchUserId AND mu.menu_id = @in_intMenuId
);

GO

-- ---- [sec].[usf_get_resouce_value]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [sec].[usf_get_resouce_value] 
(
	@in_vch_resource_group  NVARCHAR(50),
    @in_vch_resource_name   NVARCHAR(50),
	@in_vch_lang			VARCHAR(2), --EN,TH
	@in_vch_param1			NVARCHAR(50),
	@in_vch_param2			NVARCHAR(50),
	@in_vch_param3			NVARCHAR(50) = null,
	@in_vch_param4			NVARCHAR(50) = null,
	@in_vch_param5			NVARCHAR(50) = null 
)
RETURNS nvarchar(200)
AS
BEGIN 
	DECLARE @out_vch_text_value NVARCHAR(200)
	-------------------------------------------------------------------------  
	--  Set Resource based on detail in the Resource Detail table  
	-------------------------------------------------------------------------  
	SELECT @out_vch_text_value = (CASE WHEN @in_vch_lang = 'EN' THEN resource_en
									WHEN @in_vch_lang = 'TH' THEN resource_th
									ELSE resource_other END) 
	FROM sec.t_com_resource
	WHERE resource_name = @in_vch_resource_name
	AND resource_group = @in_vch_resource_group
  
	-------------------------------------------------------------------------  
	--  No Value in Master Record or No Master so Set a Default   
	-------------------------------------------------------------------------  
	IF @out_vch_text_value IS NULL  
	BEGIN  
	SELECT @out_vch_text_value = 'NO RESOURCE CONFIGURED'  
	END  
  
-----------------------------------------------------------------------------------  
--                            Exit the Process  
-----------------------------------------------------------------------------------  
EXIT_LABEL:  
	
	set @out_vch_text_value = REPLACE(@out_vch_text_value,'@param1',@in_vch_param1);
	set @out_vch_text_value = REPLACE(@out_vch_text_value,'@param2',@in_vch_param2);
	set @out_vch_text_value = REPLACE(@out_vch_text_value,'@param3',@in_vch_param3);
	set @out_vch_text_value = REPLACE(@out_vch_text_value,'@param4',@in_vch_param4);
	set @out_vch_text_value = REPLACE(@out_vch_text_value,'@param5',@in_vch_param5);
	 
	-- Always leave from here.  
	RETURN @out_vch_text_value
	
END



GO

/* ==================== Views (3) ==================== */
-- ---- [sec].[v_com_application]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [sec].[v_com_application]
AS
	SELECT 
	 [app_id] 
      ,[application_name]
      ,[description] as application_description
      ,[application_of_use]
      ,[application_owner]
      ,[application_contact]
      ,[application_email]
      ,[application_expire]
      ,[license_type]
      ,[license_date]
      ,[license_update_date]
      ,[license_key]
      ,[is_active]
      ,[access_failed_count_limit]
      ,[create_by]
      ,[create_date]
      ,[update_date]
      ,[update_by]
 	FROM sec.t_com_application


GO

-- ---- [sec].[v_com_user]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [sec].[v_com_user]
AS


SELECT 
usr.user_group_id,
usr.user_id AS Id,
usr.user_id,
grp.name as group_name,
--grp.description,
usr.first_name,
usr.last_name,
usr.department,
usr.email_address,
usr.location,
usr.supervisor,
usr.locale_id,
usr.domain,
usr.is_active,
usr.create_by,
usr.create_date,
usr.update_by,
usr.update_date
FROM sec.t_com_user usr
INNER JOIN sec.t_com_user_group grp ON usr.user_group_id =  grp.user_group_id


GO

-- ---- [sec].[v_com_user_alive]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO




CREATE VIEW [sec].[v_com_user_alive] 
AS
	WITH cte AS
    (
        SELECT 
            rt.user_id,
            u.first_name,
            u.last_name,
            rt.device_info,
            rt.ip_address,
            rt.last_alive_time,
            rt.refresh_token_expiry,
			rt.is_alive,
			rt.latitude,
			rt.longitude,
			rt.accuracy,
            rt.is_revoked,
            ROW_NUMBER() OVER(PARTITION BY rt.user_id ORDER BY rt.last_alive_time DESC) AS rn
        FROM sec.t_com_refresh_token rt 
        INNER JOIN sec.t_com_user u 
            ON rt.user_id = u.user_id
    --   WHERE rt.is_revoked = 1
      --    AND rt.refresh_token_expiry > GETDATE()
    )
    SELECT 
        user_id,
        first_name,
        last_name,
        device_info,
        ip_address,
        last_alive_time,
        refresh_token_expiry,
		latitude,
		longitude,
		accuracy,
        CASE 
             WHEN refresh_token_expiry >= GETDATE() AND is_revoked = 1 THEN 'Online'
            ELSE 'Offline'
        END AS status
    FROM cte
    WHERE rn = 1;


GO

/* ==================== Stored procedures (21) ==================== */
-- ---- [sec].[usp_access_token_expire]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [sec].[usp_access_token_expire] 
    @in_vch_access_token NVARCHAR(MAX),
    @out_vch_error_code NVARCHAR(50) OUTPUT,
    @out_vch_error_message NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
			IF EXISTS (SELECT 1
			FROM sec.t_com_refresh_token
			WHERE access_token = @in_vch_access_token
			  AND is_revoked = 1
			  AND access_token_expiry > GETDATE())
			 BEGIN
				SET @out_vch_error_code = '0';
				SET @out_vch_error_message = 'success'
			 END
			 ELSE
			 BEGIN
				SET @out_vch_error_code = '1';
				SET @out_vch_error_message = 'access token expire'
			 END
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @out_vch_error_code = '1';
        SET @out_vch_error_message = ERROR_MESSAGE();
    END CATCH
END

GO

-- ---- [sec].[usp_auto_revoke_expired_refresh_token]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [sec].[usp_auto_revoke_expired_refresh_token]
  @out_vch_error_code NVARCHAR(50) OUTPUT,
    @out_vch_error_message NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
	exec sec.usp_delete_old_user_session_log;
	exec sec.usp_delete_old_refresh_token;
    BEGIN TRY
        BEGIN TRANSACTION;
		 IF EXISTS(
            SELECT 1 
            FROM sec.t_com_refresh_token
            WHERE is_revoked =1
              AND refresh_token_expiry <= GETDATE()
        )
        BEGIN
			UPDATE sec.t_com_refresh_token
			SET is_revoked = 0,
				is_alive = 0,
				revoked_date = GETDATE()
			WHERE is_revoked =1
			  AND refresh_token_expiry <= GETDATE();
			DECLARE @user_id NVARCHAR(50),
					@refresh_token NVARCHAR(MAX),
					@device_info NVARCHAR(200),
					@ip_address NVARCHAR(50),
					@out_code NVARCHAR(50),
					@out_msg NVARCHAR(500);
			DECLARE cur CURSOR FOR
				SELECT user_id, refresh_token, device_info, ip_address
				FROM sec.t_com_refresh_token
				WHERE is_revoked =1
				  AND refresh_token_expiry <= GETDATE();
			OPEN cur;
			FETCH NEXT FROM cur INTO @user_id, @refresh_token, @device_info, @ip_address;
			WHILE @@FETCH_STATUS = 0
			BEGIN
				EXEC sec.usp_insert_user_session_log
					 @in_vch_user_id = @user_id,
					 @in_vch_refresh_token = @refresh_token,
					 @in_vch_action = 'Expired',
					 @in_vch_device_info = @device_info,
					 @in_vch_ip_address = @ip_address,
					 @out_vch_error_code = @out_code OUTPUT,
					 @out_vch_error_message = @out_msg OUTPUT;
				FETCH NEXT FROM cur INTO @user_id, @refresh_token, @device_info, @ip_address;
			END
			CLOSE cur;
			DEALLOCATE cur;
			SET @out_vch_error_code = '0';
			SET @out_vch_error_message = 'Expired refresh tokens revoked successfully.';
		END
        ELSE
        BEGIN
			SET @out_vch_error_code = '0';
            SET @out_vch_error_message = 'No expired refresh token found. Nothing updated.';
        END
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        DECLARE @error_message NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error in usp_auto_revoke_expired_refresh_token: %s', 16, 1, @error_message);
    END CATCH
END

GO

-- ---- [sec].[usp_clear_logs_token]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [sec].[usp_clear_logs_token]
AS
BEGIN
    SET NOCOUNT ON;
    truncate table sec.[t_com_refresh_token];
	truncate table sec.[t_com_user_session_log];
	END

GO

-- ---- [sec].[usp_clear_user_logon_token]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [sec].[usp_clear_user_logon_token]
	@in_vch_user_id NVARCHAR(50),
	  @out_vch_error_code NVARCHAR(50) OUTPUT,
		@out_vch_error_message NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
			UPDATE sec.t_com_refresh_token
			SET is_revoked = 0,
				is_alive = 0,
				revoked_date = GETDATE()
			WHERE is_revoked = 1
			  AND user_id = @in_vch_user_id;
 		EXEC sec.usp_insert_user_session_log
					 @in_vch_user_id = @in_vch_user_id,
					 @in_vch_refresh_token = '',
					 @in_vch_action = 'CLEAR LOGON',
					 @in_vch_device_info = '',
					 @in_vch_ip_address = '',
					 @out_vch_error_code = @out_vch_error_code OUTPUT,
					 @out_vch_error_message = @out_vch_error_message OUTPUT;
	END

GO

-- ---- [sec].[usp_delete_old_refresh_token]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [sec].[usp_delete_old_refresh_token]
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @batch_size INT = 5000;
    DECLARE @row_count INT = 1;
    WHILE (@row_count > 0)
    BEGIN
        DELETE TOP (@batch_size)
        FROM sec.t_com_refresh_token
        WHERE create_date < DATEADD(MONTH, -1, GETDATE());
        SET @row_count = @@ROWCOUNT;
    END
END

GO

-- ---- [sec].[usp_delete_old_user_session_log]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [sec].[usp_delete_old_user_session_log]
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @batch_size INT = 5000;
    DECLARE @row_count INT = 1;
    WHILE (@row_count > 0)
    BEGIN
        DELETE TOP (@batch_size)
        FROM sec.t_com_user_session_log
        WHERE log_time < DATEADD(MONTH, -1, GETDATE());
        SET @row_count = @@ROWCOUNT;
    END
END

GO

-- ---- [sec].[usp_get_menu_assign]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [sec].[usp_get_menu_assign]
     @in_int_user_group_id int,
     @in_vch_platform NVARCHAR(200),
	 @in_vch_user_id NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
   SELECT
    grpMenu.user_group_id,
    grpMenu.is_add_view,
    grpMenu.is_edit_view,
    grpMenu.is_delete_view,
    grpMenu.is_view,
    menu.menu_id,
    ISNULL(menu.parent_menu_id,0) parent_menu_id,
    menu.is_active,
    menu.app_id,
    menu.menu_name,
    menu.menu_group,
    menu.platform,
    menu.process,
    menu.menu_sequence,
    menu.menu_group_sequence,
	fav.manu_favorite_id
FROM [sec].[t_com_menu] menu
LEFT JOIN [sec].[t_com_menu_favorite] fav on fav.menu_id = menu.menu_id  AND (
            @in_vch_user_id IS NULL
            OR @in_vch_user_id = ''
            OR fav.user_id = @in_vch_user_id
        )
LEFT JOIN [sec].[t_com_user_group_menu] grpMenu 
       ON grpMenu.menu_id = menu.menu_id
       AND grpMenu.user_group_id = @in_int_user_group_id  
WHERE menu.is_active = 1 AND menu.platform = @in_vch_platform 
ORDER BY menu.menu_group_sequence, menu.menu_sequence;
END

GO

-- ---- [sec].[usp_get_resouce_value]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [sec].[usp_get_resouce_value] 
	@in_vch_resource_group NVARCHAR(50),
    @in_vch_resource_name  NVARCHAR(50),
	@in_vch_lang			VARCHAR(2), --EN,TH
	@in_vch_param1			NVARCHAR(50),
	@in_vch_param2			NVARCHAR(50),
	@in_vch_param3			NVARCHAR(50) = null,
	@in_vch_param4			NVARCHAR(50) = null,
	@in_vch_param5			NVARCHAR(50) = null,
	@out_vch_text_value		NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON; 
 -------------------------------------------------------------------------  
 --  Set Resource based on detail in the Resource Detail table  
 -------------------------------------------------------------------------  
    SELECT @out_vch_text_value = (CASE WHEN @in_vch_lang = 'EN' THEN resource_en
									   WHEN @in_vch_lang = 'TH' THEN resource_th
									   ELSE resource_other END) 
	 FROM sec.t_com_resource
	 WHERE resource_name = @in_vch_resource_name
	 AND resource_group = @in_vch_resource_group
  
 -------------------------------------------------------------------------  
 --  No Value in Master Record or No Master so Set a Default   
 -------------------------------------------------------------------------  
 IF @out_vch_text_value IS NULL  
 BEGIN  
	SELECT @out_vch_text_value = 'NO RESOURCE CONFIGURED'  
 END  
  
-----------------------------------------------------------------------------------  
--                            Exit the Process  
-----------------------------------------------------------------------------------  
EXIT_LABEL:  
	
	set @out_vch_text_value = REPLACE(@out_vch_text_value,'@param1',@in_vch_param1);
	set @out_vch_text_value = REPLACE(@out_vch_text_value,'@param2',@in_vch_param2);
	set @out_vch_text_value = REPLACE(@out_vch_text_value,'@param3',@in_vch_param3);
	set @out_vch_text_value = REPLACE(@out_vch_text_value,'@param4',@in_vch_param4);
	set @out_vch_text_value = REPLACE(@out_vch_text_value,'@param5',@in_vch_param5);
	
    -- Always leave from here.  
    select @out_vch_text_value AS value
	
END



GO

-- ---- [sec].[usp_get_user_alive]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [sec].[usp_get_user_alive]
AS
BEGIN
    SET NOCOUNT ON;
    ;WITH cte AS
    (
        SELECT 
            rt.user_id,
            u.first_name,
            u.last_name,
            rt.device_info,
            rt.ip_address,
            rt.last_alive_time,
            rt.refresh_token_expiry,
			rt.is_alive,
            ROW_NUMBER() OVER(PARTITION BY rt.user_id ORDER BY rt.last_alive_time DESC) AS rn
        FROM sec.t_com_refresh_token rt
        INNER JOIN sec.t_com_user u
            ON rt.user_id = u.user_id
    )
    SELECT 
        user_id,
        first_name,
        last_name,
        device_info,
        ip_address,
        last_alive_time,
        refresh_token_expiry,
        CASE 
            WHEN (last_alive_time >= DATEADD(MINUTE, -5, GETDATE()) AND is_alive = 1) THEN 'Online'
            ELSE 'Offline'
        END AS status
    FROM cte
    WHERE rn = 1
    ORDER BY last_alive_time DESC;
END

GO

-- ---- [sec].[usp_insert_application]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [sec].[usp_insert_application] 
    @in_vch_application_name NVARCHAR(200),
	@in_vch_application_description NVARCHAR(200) =null,
	@in_vch_application_of_use VARCHAR(200),
	@in_vch_application_owner  NVARCHAR(200),
	@in_vch_application_contact NVARCHAR(200),
	@in_vch_application_email NVARCHAR(200),
	@in_vch_application_expire VARCHAR(200),
	@in_vch_license_key VARCHAR(1000),
	@in_vch_license_type VARCHAR(50),
	@in_vch_create_by NVARCHAR(40),
    @out_vch_error_code NVARCHAR(50) OUTPUT,
    @out_vch_error_message NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
			IF ISNULL(@in_vch_application_name,'') = '' OR
			ISNULL(@in_vch_application_of_use,'') = '' OR
			ISNULL(@in_vch_application_owner,'') = '' OR
			ISNULL(@in_vch_application_contact,'') = '' OR
			ISNULL(@in_vch_application_email,'') = '' OR
			ISNULL(@in_vch_application_expire,'') = '' 
			BEGIN
				SET @out_vch_error_code = '1';
				SET @out_vch_error_message = 'Request Missing Field.';
			END
			ELSE IF EXISTS(SELECT 1 FROM sec.t_com_application WHERE application_name = @in_vch_application_name)
			BEGIN
				SET @out_vch_error_code = '1';
				SET @out_vch_error_message = 'Application Name Dublicate';
			END
			ELSE
			BEGIN
				INSERT INTO [sec].[t_com_application] (
					application_name,
					description,
					application_of_use,
					application_owner,
					application_contact,
					application_email,
					application_expire,
					license_date,
					license_key,
					create_by,
					license_type
				)
				VALUES
				(
					@in_vch_application_name,
					@in_vch_application_description,
					@in_vch_application_of_use,
					@in_vch_application_owner,
					@in_vch_application_contact,
					@in_vch_application_email,
					@in_vch_application_expire,
					GETDATE(),
					@in_vch_license_key,
					@in_vch_create_by,
					@in_vch_license_type
				);
				 IF @@ROWCOUNT = 0
					BEGIN
						SET @out_vch_error_code = '1';
						SET @out_vch_error_message = 'Add Application Failed!.';
					END
				ELSE
				BEGIN
					SET @out_vch_error_code = '0';
					SET @out_vch_error_message = @in_vch_license_key;
				END
			END
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @out_vch_error_code = '1';
        SET @out_vch_error_message = ERROR_MESSAGE();
    END CATCH
END

GO

-- ---- [sec].[usp_insert_resource]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [sec].[usp_insert_resource]
(
    @v_vch_app_id         INT,
    @v_vch_platfrom       VARCHAR(20),
    @v_vch_resource_group NVARCHAR(50),
    @v_vch_resource_name  NVARCHAR(50),
    @v_vch_resource_en    NVARCHAR(200),
    @v_vch_resource_tH    NVARCHAR(200),
    @v_vch_schema         VARCHAR(15) 
)
AS
IF NOT EXISTS (SELECT 1 FROM [sec].[t_com_resource] WHERE resource_name = @v_vch_resource_name AND resource_group = @v_vch_resource_group)
    BEGIN
        INSERT INTO [sec].[t_com_resource]
                   ( 
                   [app_id]
                   ,[platform]
                   ,[resource_group]
                   ,[resource_name]
                   ,[resource_en]
                   ,[resource_th] 
                   ,[description_en]
                   ,[description_th] 
                   ,[is_active]
                   ,[micro_service_name]
                   ,[create_by]
                   ,[create_date])
             VALUES
                   ( @v_vch_app_id
                   ,@v_vch_platfrom
                   ,@v_vch_resource_group
                   ,@v_vch_resource_name
                   ,@v_vch_resource_en
                   ,@v_vch_resource_tH 
                   ,@v_vch_resource_en
                   ,@v_vch_resource_tH
                   ,1
                   ,@v_vch_schema
                   ,'SYSTEM'
                   ,GETDATE())
    END
ELSE    
    BEGIN
        UPDATE [sec].[t_com_resource] SET
             [platform]       = @v_vch_platfrom
            ,[resource_en]    = @v_vch_resource_en
            ,[resource_th]    = @v_vch_resource_tH
            ,[description_en] = @v_vch_resource_en
            ,[description_th] = @v_vch_resource_tH
        WHERE resource_name = @v_vch_resource_name 
        AND resource_group = @v_vch_resource_group
    END

GO

-- ---- [sec].[usp_insert_user_session_log]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [sec].[usp_insert_user_session_log]
    @in_vch_user_id NVARCHAR(50),
    @in_vch_refresh_token NVARCHAR(MAX),
    @in_vch_action NVARCHAR(50),
    @in_vch_device_info NVARCHAR(200) = NULL,
    @in_vch_ip_address NVARCHAR(50) = NULL,
    @out_vch_error_code NVARCHAR(50) OUTPUT,
    @out_vch_error_message NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        INSERT INTO sec.t_com_user_session_log
            (user_id, refresh_token, action, log_time, device_info, ip_address)
        VALUES
            (@in_vch_user_id, @in_vch_refresh_token, @in_vch_action, GETDATE(), @in_vch_device_info, @in_vch_ip_address);
        SET @out_vch_error_code = '0';
        SET @out_vch_error_message = 'Success';
    END TRY
    BEGIN CATCH
        SET @out_vch_error_code = '1';
        SET @out_vch_error_message = ERROR_MESSAGE();
    END CATCH
END

GO

-- ---- [sec].[usp_menu_favorite]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [sec].[usp_menu_favorite]
    @in_vch_user_id        NVARCHAR(50),
    @in_int_menu_id        INT,
    @out_vch_error_code    NVARCHAR(50) OUTPUT,
    @out_vch_error_message NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;
        IF EXISTS(
            SELECT 1
            FROM sec.t_com_menu_favorite
            WHERE user_id = @in_vch_user_id 
              AND menu_id = @in_int_menu_id
        )
        BEGIN
            DELETE FROM sec.t_com_menu_favorite
            WHERE user_id = @in_vch_user_id 
              AND menu_id = @in_int_menu_id;
            IF (@@ROWCOUNT = 0)
                RAISERROR('Delete failed', 16, 1);
        END
        ELSE
        BEGIN
            INSERT INTO sec.t_com_menu_favorite (menu_id, user_id, is_active, create_by)
            VALUES (@in_int_menu_id, @in_vch_user_id, 1, @in_vch_user_id);
            IF (@@ROWCOUNT = 0)
                RAISERROR('Insert failed', 16, 1);
        END
        COMMIT TRAN;
        SET @out_vch_error_code = '0';
        SET @out_vch_error_message = 'SUCCESS';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;
        SET @out_vch_error_code = ERROR_NUMBER();
        SET @out_vch_error_message = ERROR_MESSAGE();
    END CATCH
END

GO

-- ---- [sec].[usp_mobile_get_config_barcode_format]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO

CREATE   PROCEDURE [sec].[usp_mobile_get_config_barcode_format]
    @out_vch_separator      NVARCHAR(50) OUTPUT,
    @out_vch_error_code     NVARCHAR(50) OUTPUT,
    @out_vch_error_message  NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SET @out_vch_separator = N'|';
        SET @out_vch_error_code = N'0';
        SET @out_vch_error_message = N'SUCCESS';

        SELECT
            tag_function,
            tag_name,
            tag_sequence,
            CASE data_type
                WHEN 1 THEN N'STRING'
                WHEN 2 THEN N'DECIMAL'
                WHEN 3 THEN N'DATE'
                WHEN 4 THEN N'TIME'
                ELSE NULL
            END AS data_type,
            [format],
            [required]
        FROM [sec].[t_com_barcode_format]
        WHERE UPPER(LTRIM(RTRIM(is_active))) IN (N'YES', N'1', N'TRUE')
          AND UPPER(LTRIM(RTRIM(tag_function))) IN (N'TOYOTA', N'GTEC')
        ORDER BY tag_function, tag_sequence, tag_id;
    END TRY
    BEGIN CATCH
        SET @out_vch_error_code = CONVERT(NVARCHAR(50), ERROR_NUMBER());
        SET @out_vch_error_message = ERROR_MESSAGE();
    END CATCH;
END;

GO

-- ---- [sec].[usp_refresh_token]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO
CREATE   PROCEDURE [sec].[usp_refresh_token]
    @in_vch_user_id NVARCHAR(50),
    @in_vch_access_token NVARCHAR(MAX),
    @in_vch_refresh_token NVARCHAR(MAX),
    @in_vch_new_refresh_token NVARCHAR(MAX) = NULL,
    @in_dt_access_token_expiry DATETIME,
    @in_dt_refresh_token_expiry DATETIME,
    @in_bit_revoke_old_token BIT = 0,
    @in_vch_device_info NVARCHAR(200),
    @in_vch_ip_address NVARCHAR(50),
    @out_vch_error_code NVARCHAR(50) OUTPUT,
    @out_vch_error_message NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @log_error_code NVARCHAR(50), @log_error_message NVARCHAR(500);
    DECLARE @refresh_token NVARCHAR(200), @device_info NVARCHAR(200);

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Expired tokens cannot block a new login.
        UPDATE sec.t_com_refresh_token
        SET is_revoked = 0,
            is_alive = 0,
            revoked_date = GETDATE()
        WHERE user_id = @in_vch_user_id
          AND is_revoked = 1
          AND refresh_token_expiry <= GETDATE();

        -- A network/IP change on the same browser must not look like another user.
        -- Only a still-valid session from another device blocks a new login.
        IF EXISTS (
            SELECT 1
            FROM sec.t_com_refresh_token
            WHERE user_id = @in_vch_user_id
              AND is_revoked = 1
              AND refresh_token_expiry > GETDATE()
              AND ISNULL(device_info, '') <> ISNULL(@in_vch_device_info, '')
        )
        BEGIN
            SET @out_vch_error_code = '1';
            SET @out_vch_error_message = 'There are other users connected.';
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Replace any remaining session from this device, even if its IP changed.
        SELECT TOP 1
            @refresh_token = refresh_token,
            @device_info = device_info
        FROM sec.t_com_refresh_token
        WHERE user_id = @in_vch_user_id
          AND is_revoked = 1
          AND refresh_token_expiry > GETDATE()
          AND ISNULL(device_info, '') = ISNULL(@in_vch_device_info, '')
        ORDER BY create_date DESC;

        IF ISNULL(@refresh_token, '') <> ''
        BEGIN
            UPDATE sec.t_com_refresh_token
            SET is_alive = 0,
                is_revoked = 0,
                revoked_date = GETDATE()
            WHERE user_id = @in_vch_user_id
              AND is_revoked = 1
              AND ISNULL(device_info, '') = ISNULL(@in_vch_device_info, '');

            EXEC sec.usp_insert_user_session_log
                @in_vch_user_id = @in_vch_user_id,
                @in_vch_refresh_token = @refresh_token,
                @in_vch_action = 'Revoke',
                @in_vch_device_info = @device_info,
                @in_vch_ip_address = @in_vch_ip_address,
                @out_vch_error_code = @log_error_code OUTPUT,
                @out_vch_error_message = @log_error_message OUTPUT;
        END

        IF EXISTS (
            SELECT 1
            FROM sec.t_com_refresh_token
            WHERE user_id = @in_vch_user_id
              AND refresh_token = @in_vch_new_refresh_token
              AND is_revoked = 0
              AND refresh_token_expiry > GETDATE()
        )
        BEGIN
            IF @in_bit_revoke_old_token = 1
            BEGIN
                UPDATE sec.t_com_refresh_token
                SET is_revoked = 0,
                    revoked_date = GETDATE(),
                    is_alive = 0,
                    last_alive_time = GETDATE()
                WHERE user_id = @in_vch_user_id
                  AND refresh_token = @in_vch_refresh_token
                  AND is_revoked = 1;

                EXEC sec.usp_insert_user_session_log
                    @in_vch_user_id = @in_vch_user_id,
                    @in_vch_refresh_token = @in_vch_refresh_token,
                    @in_vch_action = 'Revoke',
                    @in_vch_device_info = @in_vch_device_info,
                    @in_vch_ip_address = @in_vch_ip_address,
                    @out_vch_error_code = @log_error_code OUTPUT,
                    @out_vch_error_message = @log_error_message OUTPUT;
            END

            INSERT INTO sec.t_com_refresh_token
                (user_id, access_token, refresh_token,
                 access_token_expiry, refresh_token_expiry,
                 is_revoked, create_date, device_info, ip_address)
            VALUES
                (@in_vch_user_id, @in_vch_access_token, @in_vch_new_refresh_token,
                 @in_dt_access_token_expiry, @in_dt_refresh_token_expiry,
                 1, GETDATE(), @in_vch_device_info, @in_vch_ip_address);

            EXEC sec.usp_insert_user_session_log
                @in_vch_user_id = @in_vch_user_id,
                @in_vch_refresh_token = @in_vch_new_refresh_token,
                @in_vch_action = 'Refresh',
                @in_vch_device_info = @in_vch_device_info,
                @in_vch_ip_address = @in_vch_ip_address,
                @out_vch_error_code = @log_error_code OUTPUT,
                @out_vch_error_message = @log_error_message OUTPUT;

            SET @out_vch_error_code = '0';
            SET @out_vch_error_message = 'Access token updated successfully.';
        END
        ELSE
        BEGIN
            INSERT INTO sec.t_com_refresh_token
                (user_id, access_token, refresh_token,
                 access_token_expiry, refresh_token_expiry,
                 is_revoked, create_date, device_info, ip_address)
            VALUES
                (@in_vch_user_id, @in_vch_access_token, @in_vch_refresh_token,
                 @in_dt_access_token_expiry, @in_dt_refresh_token_expiry,
                 1, GETDATE(), @in_vch_device_info, @in_vch_ip_address);

            EXEC sec.usp_insert_user_session_log
                @in_vch_user_id = @in_vch_user_id,
                @in_vch_refresh_token = @in_vch_refresh_token,
                @in_vch_action = 'New',
                @in_vch_device_info = @in_vch_device_info,
                @in_vch_ip_address = @in_vch_ip_address,
                @out_vch_error_code = @log_error_code OUTPUT,
                @out_vch_error_message = @log_error_message OUTPUT;

            SET @out_vch_error_code = '0';
            SET @out_vch_error_message = 'New tokens inserted successfully.';
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @out_vch_error_code = '1';
        SET @out_vch_error_message = ERROR_MESSAGE();
    END CATCH
END
GO

-- ---- [sec].[usp_refresh_token_expire]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [sec].[usp_refresh_token_expire] 
    @in_vch_access_token NVARCHAR(MAX),
	@in_vch_refresh_token NVARCHAR(MAX),
	@in_vch_user_id NVARCHAR(200),
    @out_vch_error_code NVARCHAR(50) OUTPUT,
    @out_vch_error_message NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
			IF EXISTS (SELECT 1
			FROM  sec.t_com_refresh_token WHERE refresh_token = @in_vch_refresh_token and user_id = @in_vch_user_id and access_token = @in_vch_access_token and  is_revoked = 1)
			 BEGIN
				SET @out_vch_error_code = '1';
				SET @out_vch_error_message = 'refresh_token token expire'
			 END
			 ELSE
			 BEGIN
				SET @out_vch_error_code = '0';
				SET @out_vch_error_message = 'success'
			 END
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @out_vch_error_code = '1';
        SET @out_vch_error_message = ERROR_MESSAGE();
    END CATCH
END

GO

-- ---- [sec].[usp_unlock_user]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		Thawatchai
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [sec].[usp_unlock_user] 
	@in_vch_user_id NVARCHAR(50),
    @out_vch_error_code NVARCHAR(50) OUTPUT,
    @out_vch_error_message NVARCHAR(500) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
        BEGIN TRANSACTION;
			UPDATE sec.t_com_user
				SET  access_failed_count = 0
			WHERE user_id = @in_vch_user_id;
			IF @@ROWCOUNT > 0
			BEGIN
				SET @out_vch_error_code = '0';
				SET @out_vch_error_message = 'SUCCESS';
			END
			ELSE
			BEGIN
				SET @out_vch_error_code = '1';
				SET @out_vch_error_message = 'UPDATE UNLOCKED FAILED';
			END
		COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @out_vch_error_code = '1';
        SET @out_vch_error_message = ERROR_MESSAGE();
    END CATCH
END

GO

-- ---- [sec].[usp_update_access_failed]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		Thawatchai
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [sec].[usp_update_access_failed] 
	@in_vch_user_id NVARCHAR(50),
	@in_bl_update tinyint,
	@out_int_access_failed INT OUTPUT,
    @out_vch_error_code NVARCHAR(50) OUTPUT,
    @out_vch_error_message NVARCHAR(500) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
        BEGIN TRANSACTION;
		IF NOT EXISTS(SELECT 1 FROM sec.t_com_user WHERE user_id = @in_vch_user_id)
		BEGIN
			SET @out_int_access_failed = 0;
			SET @out_vch_error_code = '1';
			SET @out_vch_error_message = 'USER ID NOT FOUND';
		END
		ELSE IF @in_bl_update = 0
		BEGIN
			UPDATE sec.t_com_user
				SET access_failed_count = 0
			WHERE user_id = @in_vch_user_id;
			IF @@ROWCOUNT > 0
			BEGIN
				SET @out_vch_error_code = '0';
				SET @out_vch_error_message = 'SUCCESS';
			END
			ELSE
			BEGIN
				SET @out_int_access_failed = 0;
				SET @out_vch_error_code = '1';
				SET @out_vch_error_message = 'UPDATE ACCESS FAILED';
			END
		END
		ELSE IF @in_bl_update = 1
		BEGIN
			UPDATE sec.t_com_user
				SET access_failed_count = isnull(access_failed_count,0) + 1
				OUTPUT inserted.access_failed_count 
			WHERE user_id = @in_vch_user_id;
			IF @@ROWCOUNT > 0
			BEGIN
				SET @out_vch_error_code = '0';
				SET @out_vch_error_message = 'SUCCESS';
			END
			ELSE
			BEGIN
				SET @out_int_access_failed = 0;
				SET @out_vch_error_code = '1';
				SET @out_vch_error_message = 'UPDATE ACCESS FAILED';
			END
		END
		IF @out_vch_error_code <> 1
			SELECT @out_int_access_failed = isnull(access_failed_count,0) FROM t_com_user WHERE user_id = @in_vch_user_id;
		COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
		SET @out_int_access_failed = 0;
        SET @out_vch_error_code = '1';
        SET @out_vch_error_message = ERROR_MESSAGE();
    END CATCH
END

GO

-- ---- [sec].[usp_update_application]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [sec].[usp_update_application] 
	@in_vch_application_of_use VARCHAR(200),
	@in_vch_application_expire VARCHAR(200),
	@in_vch_license_key VARCHAR(1000),
    @out_vch_error_code NVARCHAR(50) OUTPUT,
    @out_vch_error_message NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
		DECLARE @app_id INT;
		SELECT @app_id = app_id FROM sec.t_com_application WHERE license_key = @in_vch_license_key
			IF ISNULL(@in_vch_application_expire,'') = '' OR
			ISNULL(@in_vch_application_of_use,'') = '' OR
 			ISNULL(@in_vch_license_key,'') = ''
			BEGIN
				SET @out_vch_error_code = '1';
				SET @out_vch_error_message = 'Request Missing Field.';
			END
			ELSE IF ISNULL(@app_id,'') <> '' OR @app_id <> 0
			BEGIN
				UPDATE sec.t_com_application
				SET 
					application_expire = @in_vch_application_expire,
					application_of_use = @in_vch_application_of_use,
					license_update_date = GETDATE(),
					update_date = GETDATE(),
					update_by = 'system'
				WHERE app_id = @app_id
				IF @@ROWCOUNT = 0
				BEGIN
					SET @out_vch_error_code = '1';
					SET @out_vch_error_message = 'Update license application failed.'
				END
				ELSE
				BEGIN
					SET @out_vch_error_code = '0';
					SET @out_vch_error_message = 'Update license application success';
				END
			END
			ELSE
			BEGIN
				SET @out_vch_error_code = '1';
				SET @out_vch_error_message = 'Application license Not Found!'
			END
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @out_vch_error_code = '1';
        SET @out_vch_error_message = ERROR_MESSAGE();
    END CATCH
END

GO

-- ---- [sec].[usp_update_menu_assign]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Created by GitHub Copilot in SSMS - review carefully before executing

-- =============================================
-- Modified to accept BIT parameters instead of VARCHAR(5)
-- =============================================
CREATE PROCEDURE [sec].[usp_update_menu_assign]
    @in_int_user_group_id    INT,
    @in_int_menu_id          INT,
    @in_bit_is_add_view      BIT,           -- Changed from VARCHAR(5) to BIT
    @in_bit_is_edit_view     BIT,           -- Changed from VARCHAR(5) to BIT
    @in_bit_is_delete_view   BIT,           -- Changed from VARCHAR(5) to BIT
    @in_bit_is_view          BIT,           -- Changed from VARCHAR(5) to BIT
    @in_vch_create_by        NVARCHAR(50),
    @out_vch_error_code      NVARCHAR(50)  OUTPUT,
    @out_vch_error_message   NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    -- No conversion needed - parameters are already BIT

    -- Validate user group
    IF NOT EXISTS (SELECT 1 FROM [sec].[t_com_user_group] WHERE user_group_id = @in_int_user_group_id)
    BEGIN
        SET @out_vch_error_code    = N'1';
        SET @out_vch_error_message = N'Not Found Data Group User';
        RETURN;
    END

    -- Validate menu
    IF NOT EXISTS (SELECT 1 FROM [sec].[t_com_menu] WHERE menu_id = @in_int_menu_id)
    BEGIN
        SET @out_vch_error_code    = N'1';
        SET @out_vch_error_message = N'Not Found Data Menu';
        RETURN;
    END

    -- ── Assignment already exists ─────────────────────────────────────────
    IF EXISTS (
        SELECT 1 FROM [sec].[t_com_user_group_menu]
        WHERE user_group_id = @in_int_user_group_id AND menu_id = @in_int_menu_id
    )
    BEGIN
        -- All permissions are NO (0) → remove the assignment
        IF (@in_bit_is_add_view = 0 AND @in_bit_is_edit_view = 0 AND @in_bit_is_delete_view = 0 AND @in_bit_is_view = 0)
        BEGIN
            DELETE FROM [sec].[t_com_user_group_menu]
            WHERE user_group_id = @in_int_user_group_id AND menu_id = @in_int_menu_id;

            UPDATE [sec].[t_com_menu_favorite]
            SET    is_active = 0
            WHERE  menu_id = @in_int_menu_id;
        END
        ELSE
        BEGIN
            UPDATE [sec].[t_com_user_group_menu]
            SET    is_add_view    = @in_bit_is_add_view,
                   is_edit_view   = @in_bit_is_edit_view,
                   is_delete_view = @in_bit_is_delete_view,
                   is_view        = @in_bit_is_view
            WHERE  user_group_id = @in_int_user_group_id AND menu_id = @in_int_menu_id;
        END

        SET @out_vch_error_code    = N'0';
        SET @out_vch_error_message = N'Success';
    END
    -- ── New assignment ────────────────────────────────────────────────────
    ELSE
    BEGIN
        IF (@in_bit_is_add_view = 1 OR @in_bit_is_edit_view = 1 OR @in_bit_is_delete_view = 1 OR @in_bit_is_view = 1)
        BEGIN
            INSERT INTO [sec].[t_com_user_group_menu]
                ([user_group_id], [menu_id],
                 [is_add_view], [is_edit_view], [is_delete_view], [is_view],
                 [create_by], [create_date])
            VALUES
                (@in_int_user_group_id, @in_int_menu_id,
                 @in_bit_is_add_view, @in_bit_is_edit_view, @in_bit_is_delete_view, @in_bit_is_view,
                 @in_vch_create_by, GETDATE());

            UPDATE [sec].[t_com_menu_favorite]
            SET    is_active = 1
            WHERE  menu_id = @in_int_menu_id;
        END

        SET @out_vch_error_code    = N'0';
        SET @out_vch_error_message = N'Success';
    END
END

GO

-- ---- [sec].[usp_update_user_alive]
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [sec].[usp_update_user_alive] 
    @in_vch_refresh_token NVARCHAR(MAX),
    @in_vch_device_info NVARCHAR(200),
    @in_vch_ip_address NVARCHAR(50),
	@in_del_latitude VARCHAR(40) =NULL,
	@in_del_longitude VARCHAR(40) = NULL,
	@in_del_accuracy VARCHAR(40) = NULL,
	@in_big_timestamp DATETIME  = NULL,
    @out_vch_error_code NVARCHAR(50) OUTPUT,
    @out_vch_error_message NVARCHAR(500) OUTPUT
AS
BEGIN
     SET NOCOUNT ON;
    DECLARE @user_id NVARCHAR(200);
    DECLARE @log_error_code NVARCHAR(50), @log_error_message NVARCHAR(500);
    BEGIN TRY
        BEGIN TRANSACTION;
        -- clear expire token
       
        EXEC	[sec].[usp_auto_revoke_expired_refresh_token]
		        @out_vch_error_code = @out_vch_error_code OUTPUT,
		        @out_vch_error_message = @out_vch_error_message OUTPUT



        SELECT @user_id = user_id
        FROM sec.t_com_refresh_token
        WHERE refresh_token = @in_vch_refresh_token;
        IF @user_id IS NOT NULL
           AND EXISTS(
               SELECT 1 
               FROM sec.t_com_refresh_token
               WHERE refresh_token = @in_vch_refresh_token
                 AND is_revoked = 1
                 AND refresh_token_expiry > GETDATE()
           )
        BEGIN
            UPDATE sec.t_com_refresh_token
            SET last_alive_time = GETDATE(),
                device_info = COALESCE(@in_vch_device_info, device_info),
                ip_address = COALESCE(@in_vch_ip_address, ip_address),
				latitude = @in_del_latitude,
				longitude = @in_del_longitude,
				accuracy = @in_del_accuracy
            WHERE refresh_token = @in_vch_refresh_token;
            EXEC sec.usp_insert_user_session_log
                @in_vch_user_id = @user_id,
                @in_vch_refresh_token = @in_vch_refresh_token,
                @in_vch_action = 'Alive',
                @in_vch_device_info = @in_vch_device_info,
                @in_vch_ip_address = @in_vch_ip_address,
                @out_vch_error_code = @log_error_code OUTPUT,
                @out_vch_error_message = @log_error_message OUTPUT;
            SET @out_vch_error_code = @log_error_code;
            SET @out_vch_error_message = @log_error_message;
        END
        ELSE
        BEGIN
            UPDATE sec.t_com_refresh_token
            SET last_alive_time = GETDATE(),
                is_revoked = 0,
                revoked_date = GETDATE()
            WHERE refresh_token = @in_vch_refresh_token;
            IF @user_id IS NOT NULL
            BEGIN
                EXEC sec.usp_insert_user_session_log
                    @in_vch_user_id = @user_id,
                    @in_vch_refresh_token = @in_vch_refresh_token,
                    @in_vch_action = 'ExpiredOrRevoked',
                    @in_vch_device_info = @in_vch_device_info,
                    @in_vch_ip_address = @in_vch_ip_address,
                    @out_vch_error_code = @log_error_code OUTPUT,
                    @out_vch_error_message = @log_error_message OUTPUT;
            END
            SET @out_vch_error_code = '1';
            SET @out_vch_error_message = 'Refresh token not active or expired';
        END
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @out_vch_error_code = '1';
        SET @out_vch_error_message = ERROR_MESSAGE();
    END CATCH
END

GO

