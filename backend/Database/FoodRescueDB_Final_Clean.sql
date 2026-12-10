/*
  FoodRescueDB - full export (schema + constraints + indexes + data).
  Data is exactly as exported; only the start of the script was changed:
   - the database is created if it does not exist
   - foreign keys pointing at the 9 tables are removed, then the tables are dropped with IF EXISTS, so it runs on a fresh or an existing database
  WARNING: it re-creates the 9 project tables, so run it on a dev database only.
*/
IF DB_ID('FoodRescueDB') IS NULL
    CREATE DATABASE [FoodRescueDB];
GO
USE [FoodRescueDB]
GO
-- 1) أي Foreign Key من أي جدول (حتى لو مش من الـ 9) بيشاور على الجداول دي بيتشال الأول،
--    عشان المسح ما يفشلش لو في جداول زيادة (زي HistoricalOrders أو Meals من ملف تاني)
DECLARE @sql NVARCHAR(MAX) = N'';
SELECT @sql += N'ALTER TABLE ' + QUOTENAME(OBJECT_SCHEMA_NAME(fk.parent_object_id)) + N'.' + QUOTENAME(OBJECT_NAME(fk.parent_object_id))
             + N' DROP CONSTRAINT ' + QUOTENAME(fk.name) + N';' + CHAR(10)
FROM sys.foreign_keys AS fk
WHERE fk.referenced_object_id IN (
    OBJECT_ID(N'dbo.Users'), OBJECT_ID(N'dbo.Restaurants'), OBJECT_ID(N'dbo.Charities'),
    OBJECT_ID(N'dbo.Volunteers'), OBJECT_ID(N'dbo.Donations'), OBJECT_ID(N'dbo.DonationRequests'),
    OBJECT_ID(N'dbo.Deliveries'), OBJECT_ID(N'dbo.Predictions'), OBJECT_ID(N'dbo.Notifications'));
IF LEN(@sql) > 0 EXEC sp_executesql @sql;
GO
-- 2) بعدين الجداول التسعة تتمسح
DROP TABLE IF EXISTS [dbo].[Notifications];
DROP TABLE IF EXISTS [dbo].[Predictions];
DROP TABLE IF EXISTS [dbo].[Deliveries];
DROP TABLE IF EXISTS [dbo].[DonationRequests];
DROP TABLE IF EXISTS [dbo].[Donations];
DROP TABLE IF EXISTS [dbo].[Volunteers];
DROP TABLE IF EXISTS [dbo].[Charities];
DROP TABLE IF EXISTS [dbo].[Restaurants];
DROP TABLE IF EXISTS [dbo].[Users];
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Charities](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[UserId] [int] NOT NULL,
	[Name] [nvarchar](150) NOT NULL,
	[City] [nvarchar](50) NULL,
	[Address] [nvarchar](255) NULL,
	[Latitude] [decimal](9, 6) NULL,
	[Longitude] [decimal](9, 6) NULL,
	[Capacity] [int] NOT NULL,
	[CurrentDemand] [int] NOT NULL,
 CONSTRAINT [PK_Charities] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Deliveries]    Script Date: 11/29/2026 8:32:23 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Deliveries](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[DonationRequestId] [int] NOT NULL,
	[VolunteerId] [int] NULL,
	[Status] [varchar](20) NOT NULL,
	[PickupTime] [datetime] NULL,
	[DeliveryTime] [datetime] NULL,
 CONSTRAINT [PK_Deliveries] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[DonationRequests]    Script Date: 11/29/2026 8:32:23 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DonationRequests](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[DonationId] [int] NOT NULL,
	[CharityId] [int] NOT NULL,
	[Status] [varchar](20) NOT NULL,
	[RequestedAt] [datetime] NOT NULL,
 CONSTRAINT [PK_DonationRequests] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Donations]    Script Date: 11/29/2026 8:32:23 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Donations](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[RestaurantId] [int] NOT NULL,
	[FoodCategory] [varchar](50) NOT NULL,
	[Quantity] [int] NOT NULL,
	[ShelfLifeHours] [int] NOT NULL,
	[ExpiryTime] [datetime] NOT NULL,
	[Status] [varchar](20) NOT NULL,
	[CreatedAt] [datetime] NOT NULL,
 CONSTRAINT [PK_Donations] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Notifications]    Script Date: 11/29/2026 8:32:23 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Notifications](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[UserId] [int] NOT NULL,
	[Message] [nvarchar](500) NOT NULL,
	[IsRead] [bit] NOT NULL,
	[CreatedAt] [datetime] NOT NULL,
 CONSTRAINT [PK_Notifications] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Predictions]    Script Date: 11/29/2026 8:32:23 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Predictions](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[RestaurantId] [int] NOT NULL,
	[PredictionDate] [date] NOT NULL,
	[PredictedSurplus] [int] NOT NULL,
	[Confidence] [decimal](5, 2) NULL,
	[CreatedAt] [datetime] NOT NULL,
 CONSTRAINT [PK_Predictions] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Restaurants]    Script Date: 11/29/2026 8:32:23 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Restaurants](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[UserId] [int] NULL,
	[CenterId] [int] NULL,
	[CityCode] [int] NULL,
	[RegionCode] [int] NULL,
	[CenterType] [varchar](20) NULL,
	[OpArea] [decimal](5, 2) NULL,
	[Name] [nvarchar](150) NOT NULL,
	[SourceType] [varchar](20) NOT NULL,
	[City] [nvarchar](50) NULL,
	[Address] [nvarchar](255) NULL,
	[Latitude] [decimal](9, 6) NULL,
	[Longitude] [decimal](9, 6) NULL,
 CONSTRAINT [PK_Restaurants] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Users]    Script Date: 11/29/2026 8:32:23 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Users](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](100) NOT NULL,
	[Email] [varchar](150) NOT NULL,
	[PasswordHash] [varchar](255) NOT NULL,
	[Phone] [varchar](20) NULL,
	[Role] [varchar](20) NOT NULL,
	[CreatedAt] [datetime] NOT NULL,
 CONSTRAINT [PK_Users] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Volunteers]    Script Date: 11/29/2026 8:32:23 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Volunteers](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[UserId] [int] NOT NULL,
	[City] [nvarchar](50) NULL,
	[VehicleType] [varchar](30) NULL,
	[IsAvailable] [bit] NOT NULL,
 CONSTRAINT [PK_Volunteers] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET IDENTITY_INSERT [dbo].[Charities] ON 

INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (1, 78, N'Egyptian Food Bank - Citystars', N'Cairo', N'Citystars Mall, Omar Ibn El Khattab Street, Nasr City, Cairo, Egypt', CAST(30.073260 AS Decimal(9, 6)), CAST(31.345740 AS Decimal(9, 6)), 150, 120)
INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (2, 79, N'Food Aid Charity 02 - Maadi', N'Cairo', N'Maadi, Cairo, Egypt', CAST(29.960200 AS Decimal(9, 6)), CAST(31.256900 AS Decimal(9, 6)), 120, 90)
INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (3, 80, N'Food Aid Charity 03 - Heliopolis', N'Cairo', N'Heliopolis, Cairo, Egypt', CAST(30.091100 AS Decimal(9, 6)), CAST(31.322500 AS Decimal(9, 6)), 80, 60)
INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (4, 81, N'Egyptian Red Crescent - Beheira Branch', N'Beheira', N'Al Geish Street, Damanhour, Beheira, Egypt', CAST(31.041200 AS Decimal(9, 6)), CAST(30.469000 AS Decimal(9, 6)), 100, 70)
INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (5, 82, N'Farha Charity', N'Kafr El Sheikh', N'4W7R+VPV, Qism Kafr El-Shaikh, Kafr El Sheikh Governorate, Egypt', CAST(31.114738 AS Decimal(9, 6)), CAST(30.941797 AS Decimal(9, 6)), 60, 45)
INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (6, 83, N'Resala Charity Association - Shebin El-Kom', N'Menoufia', N'Talaat Harb Street, beside the Japanese School, Shebin El-Kom, Menoufia, Egypt', CAST(30.562400 AS Decimal(9, 6)), CAST(31.010100 AS Decimal(9, 6)), 140, 110)
INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (7, 84, N'Resala Charity Organization - Mansoura', N'Mansoura', N'El Rahman Street, off Ahmed Maher Street, beside El Fath Mosque, Mansoura, Dakahlia, Egypt', CAST(31.041300 AS Decimal(9, 6)), CAST(31.378500 AS Decimal(9, 6)), 90, 65)
INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (8, 85, N'Egyptian Food Bank - City Centre Alexandria', N'Alexandria', N'City Centre Alexandria, Km 6, Cairo-Alexandria Desert Road, Alexandria, Egypt', CAST(31.167612 AS Decimal(9, 6)), CAST(29.932428 AS Decimal(9, 6)), 70, 50)
INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (9, 86, N'Al Orman Association - Beheira Branch', N'Beheira', N'Building 13, near Damanhour New Bus Station, Damanhour, Beheira, Egypt', CAST(31.041000 AS Decimal(9, 6)), CAST(30.472000 AS Decimal(9, 6)), 110, 85)
INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (10, 87, N'Egyptian Red Crescent - Suez Branch', N'Suez', N'47 El Shohadaa Street, Suez, Suez Governorate, Egypt', CAST(29.968400 AS Decimal(9, 6)), CAST(32.548400 AS Decimal(9, 6)), 160, 130)
INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (11, 88, N'Resala Charity Organization - El Malaha Branch', N'Suez', N'13 El Horreya Street, El Qods Tower, El Malaha, Suez Governorate, Egypt', CAST(29.969700 AS Decimal(9, 6)), CAST(32.546200 AS Decimal(9, 6)), 50, 35)
INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (12, 89, N'Egyptian Red Crescent - Marsa Matruh Branch', N'Marsa Matruh', N'Alexandria Street, Downtown, Marsa Matruh, Matruh Governorate, Egypt', CAST(31.354300 AS Decimal(9, 6)), CAST(27.237500 AS Decimal(9, 6)), 100, 75)
INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (13, 90, N'Al Orman Association - Tanta', N'Tanta', N'El Guish Street, Intersection of Taha El Hakim Street, Zahana Tower, Tanta, Gharbia, Egypt', CAST(30.790750 AS Decimal(9, 6)), CAST(30.994680 AS Decimal(9, 6)), 70, 55)
INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (14, 91, N'Misr El Kheir Foundation - Marsa Matruh Branch', N'Marsa Matruh', N'26 Alam El Roum Street, Downtown, Marsa Matruh, Matruh Governorate, Egypt', CAST(31.350900 AS Decimal(9, 6)), CAST(27.239100 AS Decimal(9, 6)), 60, 50)
INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (15, 92, N'Othman Charitable Establishment', N'Ismailia', N'H7R7+CM3, New Station Area, Ismailia, Egypt', CAST(30.591013 AS Decimal(9, 6)), CAST(32.264172 AS Decimal(9, 6)), 45, 30)
INSERT [dbo].[Charities] ([Id], [UserId], [Name], [City], [Address], [Latitude], [Longitude], [Capacity], [CurrentDemand]) VALUES (16, 104, N'Test Charity Tanta', N'Tanta', N'Tanta University area', CAST(30.792463 AS Decimal(9, 6)), CAST(30.999424 AS Decimal(9, 6)), 100, 50)
SET IDENTITY_INSERT [dbo].[Charities] OFF
GO
SET IDENTITY_INSERT [dbo].[Deliveries] ON 

INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (1, 1, 4, N'Delivered', CAST(N'2026-11-09T22:50:02.000' AS DateTime), CAST(N'2026-11-10T02:55:50.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (2, 2, 4, N'Delivered', CAST(N'2026-11-10T04:45:20.000' AS DateTime), CAST(N'2026-11-10T06:53:48.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (3, 3, 2, N'Delivered', CAST(N'2026-11-11T04:25:33.000' AS DateTime), CAST(N'2026-11-11T08:57:43.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (4, 4, 2, N'Delivered', CAST(N'2026-11-11T15:03:06.000' AS DateTime), CAST(N'2026-11-11T22:05:07.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (5, 5, 4, N'Delivered', CAST(N'2026-11-11T16:15:24.000' AS DateTime), CAST(N'2026-11-11T19:22:06.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (6, 6, 2, N'Delivered', CAST(N'2026-11-11T21:48:49.000' AS DateTime), CAST(N'2026-11-12T06:00:00.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (7, 7, 3, N'Delivered', CAST(N'2026-11-12T12:20:48.000' AS DateTime), CAST(N'2026-11-12T17:59:34.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (8, 8, 8, N'Delivered', CAST(N'2026-11-11T21:52:09.000' AS DateTime), CAST(N'2026-11-12T00:51:04.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (9, 9, 9, N'Delivered', CAST(N'2026-11-11T20:30:21.000' AS DateTime), CAST(N'2026-11-11T21:08:39.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (10, 10, 10, N'Delivered', CAST(N'2026-11-12T01:40:52.000' AS DateTime), CAST(N'2026-11-12T03:20:54.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (11, 11, 8, N'Delivered', CAST(N'2026-11-12T03:31:16.000' AS DateTime), CAST(N'2026-11-12T05:01:31.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (12, 12, 3, N'Delivered', CAST(N'2026-11-13T21:44:41.000' AS DateTime), CAST(N'2026-11-14T13:31:48.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (13, 13, 6, N'Delivered', CAST(N'2026-11-12T23:02:42.000' AS DateTime), CAST(N'2026-11-13T08:22:12.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (14, 14, 4, N'Delivered', CAST(N'2026-11-13T01:18:30.000' AS DateTime), CAST(N'2026-11-13T03:47:31.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (15, 15, 3, N'Delivered', CAST(N'2026-11-13T14:10:24.000' AS DateTime), CAST(N'2026-11-13T19:56:38.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (16, 16, 2, N'Delivered', CAST(N'2026-11-13T00:54:36.000' AS DateTime), CAST(N'2026-11-13T02:33:58.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (17, 17, 8, N'Delivered', CAST(N'2026-11-13T10:28:55.000' AS DateTime), CAST(N'2026-11-13T15:07:46.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (18, 18, 5, N'Delivered', CAST(N'2026-11-14T11:34:55.000' AS DateTime), CAST(N'2026-11-14T19:23:19.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (19, 19, 8, N'Delivered', CAST(N'2026-11-14T03:07:15.000' AS DateTime), CAST(N'2026-11-14T05:50:10.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (20, 20, 3, N'Delivered', CAST(N'2026-11-14T04:32:58.000' AS DateTime), CAST(N'2026-11-14T10:43:14.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (21, 21, 1, N'Delivered', CAST(N'2026-11-14T23:38:46.000' AS DateTime), CAST(N'2026-11-15T10:44:02.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (22, 22, 8, N'Delivered', CAST(N'2026-11-14T11:29:28.000' AS DateTime), CAST(N'2026-11-14T16:13:27.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (23, 23, 6, N'Delivered', CAST(N'2026-11-16T09:56:49.000' AS DateTime), CAST(N'2026-11-17T11:29:59.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (24, 24, 3, N'Delivered', CAST(N'2026-11-15T00:45:35.000' AS DateTime), CAST(N'2026-11-15T06:46:52.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (25, 25, 4, N'Delivered', CAST(N'2026-11-14T13:21:43.000' AS DateTime), CAST(N'2026-11-14T13:53:20.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (26, 26, 6, N'Delivered', CAST(N'2026-11-15T00:39:14.000' AS DateTime), CAST(N'2026-11-15T05:57:48.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (27, 27, 7, N'Delivered', CAST(N'2026-11-15T09:53:49.000' AS DateTime), CAST(N'2026-11-15T11:15:55.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (28, 28, 2, N'Delivered', CAST(N'2026-11-15T21:35:46.000' AS DateTime), CAST(N'2026-11-16T09:13:22.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (29, 29, 7, N'Delivered', CAST(N'2026-11-16T04:11:40.000' AS DateTime), CAST(N'2026-11-16T15:03:08.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (30, 30, 3, N'Delivered', CAST(N'2026-11-16T03:00:16.000' AS DateTime), CAST(N'2026-11-16T05:52:38.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (31, 31, 5, N'Delivered', CAST(N'2026-11-16T14:44:14.000' AS DateTime), CAST(N'2026-11-16T23:26:42.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (32, 32, 2, N'Delivered', CAST(N'2026-11-17T06:03:39.000' AS DateTime), CAST(N'2026-11-17T20:23:44.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (33, 33, 2, N'Delivered', CAST(N'2026-11-17T01:53:53.000' AS DateTime), CAST(N'2026-11-17T08:19:33.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (34, 34, 2, N'Delivered', CAST(N'2026-11-17T01:23:34.000' AS DateTime), CAST(N'2026-11-17T04:36:15.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (35, 35, 6, N'Delivered', CAST(N'2026-11-16T16:01:30.000' AS DateTime), CAST(N'2026-11-16T16:36:57.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (36, 36, 4, N'Delivered', CAST(N'2026-11-17T10:31:21.000' AS DateTime), CAST(N'2026-11-17T15:37:50.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (37, 37, 9, N'Delivered', CAST(N'2026-11-17T16:53:16.000' AS DateTime), CAST(N'2026-11-17T19:20:09.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (38, 38, 5, N'Delivered', CAST(N'2026-11-18T15:33:30.000' AS DateTime), CAST(N'2026-11-18T23:10:42.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (39, 39, 4, N'Delivered', CAST(N'2026-11-17T16:02:06.000' AS DateTime), CAST(N'2026-11-17T16:45:54.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (40, 40, 4, N'Delivered', CAST(N'2026-11-17T19:06:32.000' AS DateTime), CAST(N'2026-11-17T20:15:03.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (41, 41, 2, N'Delivered', CAST(N'2026-11-17T23:32:18.000' AS DateTime), CAST(N'2026-11-18T01:33:06.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (42, 42, 7, N'Delivered', CAST(N'2026-11-18T04:38:00.000' AS DateTime), CAST(N'2026-11-18T06:13:19.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (43, 43, 7, N'Delivered', CAST(N'2026-11-18T20:50:03.000' AS DateTime), CAST(N'2026-11-19T04:39:13.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (44, 44, 5, N'Delivered', CAST(N'2026-11-18T13:55:33.000' AS DateTime), CAST(N'2026-11-18T14:49:59.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (45, 45, 2, N'Delivered', CAST(N'2026-11-18T16:05:56.000' AS DateTime), CAST(N'2026-11-18T16:41:26.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (46, 46, 1, N'Delivered', CAST(N'2026-11-19T08:44:43.000' AS DateTime), CAST(N'2026-11-19T11:26:56.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (47, 47, 9, N'Delivered', CAST(N'2026-11-19T08:37:30.000' AS DateTime), CAST(N'2026-11-19T10:37:02.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (48, 48, 2, N'Delivered', CAST(N'2026-11-19T03:57:54.000' AS DateTime), CAST(N'2026-11-19T04:43:42.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (49, 49, 10, N'Delivered', CAST(N'2026-11-19T20:02:49.000' AS DateTime), CAST(N'2026-11-19T23:54:08.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (50, 50, 8, N'Delivered', CAST(N'2026-11-19T23:15:43.000' AS DateTime), CAST(N'2026-11-20T03:36:28.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (51, 51, 3, N'Delivered', CAST(N'2026-11-20T01:17:03.000' AS DateTime), CAST(N'2026-11-20T08:37:44.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (52, 52, 5, N'Delivered', CAST(N'2026-11-19T18:34:57.000' AS DateTime), CAST(N'2026-11-19T20:20:42.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (53, 53, 6, N'Delivered', CAST(N'2026-11-20T11:17:43.000' AS DateTime), CAST(N'2026-11-20T20:08:39.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (54, 54, 8, N'Delivered', CAST(N'2026-11-20T10:02:34.000' AS DateTime), CAST(N'2026-11-20T12:07:44.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (55, 55, 7, N'Delivered', CAST(N'2026-11-20T06:36:06.000' AS DateTime), CAST(N'2026-11-20T07:06:54.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (56, 56, 3, N'Delivered', CAST(N'2026-11-20T16:02:14.000' AS DateTime), CAST(N'2026-11-20T18:53:01.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (57, 57, 7, N'Delivered', CAST(N'2026-11-20T14:12:13.000' AS DateTime), CAST(N'2026-11-20T15:32:20.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (58, 58, 1, N'Delivered', CAST(N'2026-11-20T16:34:19.000' AS DateTime), CAST(N'2026-11-20T18:32:49.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (59, 59, 8, N'Delivered', CAST(N'2026-11-20T15:11:16.000' AS DateTime), CAST(N'2026-11-20T15:43:21.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (60, 60, 7, N'Delivered', CAST(N'2026-11-20T18:28:00.000' AS DateTime), CAST(N'2026-11-20T19:37:47.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (61, 61, 7, N'Delivered', CAST(N'2026-11-21T07:23:45.000' AS DateTime), CAST(N'2026-11-21T16:42:44.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (62, 62, 4, N'Delivered', CAST(N'2026-11-21T02:15:00.000' AS DateTime), CAST(N'2026-11-21T03:25:35.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (63, 63, 7, N'Delivered', CAST(N'2026-11-21T05:08:21.000' AS DateTime), CAST(N'2026-11-21T06:37:35.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (64, 64, 2, N'Delivered', CAST(N'2026-11-21T18:00:05.000' AS DateTime), CAST(N'2026-11-21T20:27:00.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (65, 65, 4, N'Delivered', CAST(N'2026-11-21T20:20:28.000' AS DateTime), CAST(N'2026-11-22T00:29:36.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (66, 66, 3, N'Delivered', CAST(N'2026-11-22T04:02:56.000' AS DateTime), CAST(N'2026-11-22T13:18:10.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (67, 67, 9, N'Delivered', CAST(N'2026-11-22T08:07:51.000' AS DateTime), CAST(N'2026-11-22T14:48:48.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (68, 68, 7, N'Delivered', CAST(N'2026-11-22T03:22:32.000' AS DateTime), CAST(N'2026-11-22T08:45:59.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (69, 69, 1, N'Delivered', CAST(N'2026-11-22T15:19:20.000' AS DateTime), CAST(N'2026-11-22T19:59:04.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (70, 70, 4, N'Delivered', CAST(N'2026-11-22T04:26:28.000' AS DateTime), CAST(N'2026-11-22T06:23:04.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (71, 71, 1, N'Delivered', CAST(N'2026-11-22T14:02:07.000' AS DateTime), CAST(N'2026-11-22T18:49:25.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (72, 72, 10, N'Delivered', CAST(N'2026-11-22T13:41:17.000' AS DateTime), CAST(N'2026-11-22T22:58:04.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (73, 73, 2, N'Delivered', CAST(N'2026-11-22T12:29:50.000' AS DateTime), CAST(N'2026-11-22T16:39:24.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (74, 74, 4, N'Delivered', CAST(N'2026-11-22T15:38:44.000' AS DateTime), CAST(N'2026-11-22T16:46:23.000' AS DateTime))
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (75, 75, 2, N'Picked Up', CAST(N'2026-11-23T05:30:11.000' AS DateTime), NULL)
INSERT [dbo].[Deliveries] ([Id], [DonationRequestId], [VolunteerId], [Status], [PickupTime], [DeliveryTime]) VALUES (76, 76, 11, N'Delivered', CAST(N'2026-11-29T18:40:21.957' AS DateTime), CAST(N'2026-11-29T18:43:03.903' AS DateTime))
SET IDENTITY_INSERT [dbo].[Deliveries] OFF
GO
SET IDENTITY_INSERT [dbo].[DonationRequests] ON 

INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (1, 1, 2, N'Accepted', CAST(N'2026-11-09T17:19:03.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (2, 3, 2, N'Accepted', CAST(N'2026-11-10T04:00:17.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (3, 5, 5, N'Accepted', CAST(N'2026-11-11T01:14:05.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (4, 6, 5, N'Accepted', CAST(N'2026-11-11T08:11:08.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (5, 7, 4, N'Accepted', CAST(N'2026-11-11T12:47:36.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (6, 8, 5, N'Accepted', CAST(N'2026-11-11T17:27:57.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (7, 9, 8, N'Accepted', CAST(N'2026-11-12T02:47:43.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (8, 11, 14, N'Accepted', CAST(N'2026-11-11T19:06:48.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (9, 13, 15, N'Accepted', CAST(N'2026-11-11T19:49:49.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (10, 14, 2, N'Accepted', CAST(N'2026-11-12T00:17:07.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (11, 15, 14, N'Accepted', CAST(N'2026-11-12T01:44:00.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (12, 17, 8, N'Accepted', CAST(N'2026-11-13T07:14:28.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (13, 18, 9, N'Accepted', CAST(N'2026-11-12T18:44:59.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (14, 19, 1, N'Accepted', CAST(N'2026-11-12T22:59:38.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (15, 20, 9, N'Accepted', CAST(N'2026-11-13T05:08:36.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (16, 21, 7, N'Accepted', CAST(N'2026-11-13T00:03:04.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (17, 22, 14, N'Accepted', CAST(N'2026-11-13T08:58:40.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (18, 23, 6, N'Accepted', CAST(N'2026-11-13T22:29:16.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (19, 24, 14, N'Accepted', CAST(N'2026-11-13T20:05:23.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (20, 25, 9, N'Accepted', CAST(N'2026-11-14T01:08:47.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (21, 27, 4, N'Accepted', CAST(N'2026-11-14T12:40:15.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (22, 28, 14, N'Accepted', CAST(N'2026-11-14T03:59:44.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (23, 29, 8, N'Accepted', CAST(N'2026-11-15T09:45:58.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (24, 30, 9, N'Accepted', CAST(N'2026-11-14T16:58:20.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (25, 31, 2, N'Accepted', CAST(N'2026-11-14T12:23:56.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (26, 32, 8, N'Accepted', CAST(N'2026-11-14T21:36:28.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (27, 34, 11, N'Accepted', CAST(N'2026-11-15T07:39:46.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (28, 35, 5, N'Accepted', CAST(N'2026-11-15T15:15:13.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (29, 36, 12, N'Accepted', CAST(N'2026-11-15T21:41:30.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (30, 37, 8, N'Accepted', CAST(N'2026-11-15T23:56:42.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (31, 39, 5, N'Accepted', CAST(N'2026-11-16T10:12:36.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (32, 40, 7, N'Accepted', CAST(N'2026-11-16T15:43:08.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (33, 43, 6, N'Accepted', CAST(N'2026-11-16T14:13:31.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (34, 44, 6, N'Accepted', CAST(N'2026-11-16T20:58:48.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (35, 45, 8, N'Accepted', CAST(N'2026-11-16T15:09:08.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (36, 46, 2, N'Accepted', CAST(N'2026-11-17T05:07:34.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (37, 47, 15, N'Accepted', CAST(N'2026-11-17T10:33:23.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (38, 48, 7, N'Accepted', CAST(N'2026-11-18T08:49:41.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (39, 50, 1, N'Accepted', CAST(N'2026-11-17T15:07:17.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (40, 51, 4, N'Accepted', CAST(N'2026-11-17T18:33:07.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (41, 52, 7, N'Accepted', CAST(N'2026-11-17T21:32:48.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (42, 54, 12, N'Accepted', CAST(N'2026-11-18T02:20:24.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (43, 55, 11, N'Accepted', CAST(N'2026-11-18T15:11:17.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (44, 56, 7, N'Accepted', CAST(N'2026-11-18T12:20:08.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (45, 57, 7, N'Accepted', CAST(N'2026-11-18T15:27:20.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (46, 58, 3, N'Accepted', CAST(N'2026-11-19T04:48:57.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (47, 59, 15, N'Accepted', CAST(N'2026-11-19T05:38:08.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (48, 61, 6, N'Accepted', CAST(N'2026-11-19T03:01:07.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (49, 62, 1, N'Accepted', CAST(N'2026-11-19T11:49:10.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (50, 64, 13, N'Accepted', CAST(N'2026-11-19T19:21:00.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (51, 65, 9, N'Accepted', CAST(N'2026-11-19T20:17:28.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (52, 66, 7, N'Accepted', CAST(N'2026-11-19T17:17:25.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (53, 69, 8, N'Accepted', CAST(N'2026-11-20T03:47:12.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (54, 70, 14, N'Accepted', CAST(N'2026-11-20T07:46:28.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (55, 72, 11, N'Accepted', CAST(N'2026-11-20T06:18:32.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (56, 74, 9, N'Accepted', CAST(N'2026-11-20T12:05:02.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (57, 75, 12, N'Accepted', CAST(N'2026-11-20T10:57:14.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (58, 77, 2, N'Accepted', CAST(N'2026-11-20T15:11:05.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (59, 78, 13, N'Accepted', CAST(N'2026-11-20T14:42:55.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (60, 79, 11, N'Accepted', CAST(N'2026-11-20T17:45:08.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (61, 80, 12, N'Accepted', CAST(N'2026-11-21T03:13:01.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (62, 81, 2, N'Accepted', CAST(N'2026-11-21T00:47:17.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (63, 82, 12, N'Accepted', CAST(N'2026-11-21T03:52:22.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (64, 83, 5, N'Accepted', CAST(N'2026-11-21T12:44:52.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (65, 84, 4, N'Accepted', CAST(N'2026-11-21T18:01:08.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (66, 85, 8, N'Accepted', CAST(N'2026-11-21T23:31:32.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (67, 87, 15, N'Accepted', CAST(N'2026-11-22T05:19:29.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (68, 88, 12, N'Accepted', CAST(N'2026-11-21T20:41:00.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (69, 89, 2, N'Accepted', CAST(N'2026-11-22T07:47:44.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (70, 91, 1, N'Accepted', CAST(N'2026-11-22T02:09:23.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (71, 92, 3, N'Accepted', CAST(N'2026-11-22T08:56:36.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (72, 93, 2, N'Accepted', CAST(N'2026-11-22T08:45:27.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (73, 95, 7, N'Accepted', CAST(N'2026-11-22T08:20:23.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (74, 96, 4, N'Accepted', CAST(N'2026-11-22T15:00:36.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (75, 98, 5, N'Accepted', CAST(N'2026-11-23T01:13:38.000' AS DateTime))
INSERT [dbo].[DonationRequests] ([Id], [DonationId], [CharityId], [Status], [RequestedAt]) VALUES (76, 101, 16, N'Accepted', CAST(N'2026-11-29T18:32:02.353' AS DateTime))
SET IDENTITY_INSERT [dbo].[DonationRequests] OFF
GO
SET IDENTITY_INSERT [dbo].[Donations] ON 

INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (1, 68, N'Bakery', 16, 36, CAST(N'2026-11-11T03:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-09T15:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (2, 47, N'Meat & Poultry', 31, 6, CAST(N'2026-11-10T00:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-09T18:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (3, 75, N'Bakery', 50, 12, CAST(N'2026-11-10T13:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-10T01:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (4, 7, N'Beverages', 103, 168, CAST(N'2026-11-17T07:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-10T07:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (5, 34, N'Bakery', 21, 24, CAST(N'2026-11-11T22:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-10T22:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (6, 7, N'Bakery', 35, 36, CAST(N'2026-11-12T12:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-11T00:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (7, 41, N'Meat & Poultry', 35, 24, CAST(N'2026-11-12T06:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-11T06:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (8, 42, N'Desserts', 25, 48, CAST(N'2026-11-13T07:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-11T07:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (9, 17, N'Dairy', 30, 72, CAST(N'2026-11-14T10:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-11T10:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (10, 51, N'Fruits & Vegetables', 70, 72, CAST(N'2026-11-14T13:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-11T13:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (11, 32, N'Fruits & Vegetables', 27, 24, CAST(N'2026-11-12T13:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-11T13:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (12, 38, N'Cooked Meals', 32, 4, CAST(N'2026-11-11T18:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-11T14:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (13, 3, N'Cooked Meals', 31, 8, CAST(N'2026-11-12T03:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-11T19:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (14, 68, N'Dairy', 11, 24, CAST(N'2026-11-12T21:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-11T21:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (15, 74, N'Fruits & Vegetables', 35, 24, CAST(N'2026-11-12T23:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-11T23:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (16, 72, N'Dairy', 43, 72, CAST(N'2026-11-15T10:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-12T10:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (17, 65, N'Beverages', 73, 168, CAST(N'2026-11-19T11:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-12T11:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (18, 38, N'Fruits & Vegetables', 99, 48, CAST(N'2026-11-14T11:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-12T11:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (19, 32, N'Desserts', 40, 24, CAST(N'2026-11-13T16:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-12T16:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (20, 66, N'Dairy', 48, 72, CAST(N'2026-11-15T17:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-12T17:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (21, 69, N'Desserts', 31, 12, CAST(N'2026-11-13T09:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-12T21:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (22, 1, N'Dairy', 49, 24, CAST(N'2026-11-14T04:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-13T04:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (23, 21, N'Beverages', 108, 72, CAST(N'2026-11-16T06:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-13T06:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (24, 45, N'Desserts', 31, 48, CAST(N'2026-11-15T09:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-13T09:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (25, 59, N'Fruits & Vegetables', 94, 48, CAST(N'2026-11-15T13:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-13T13:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (26, 62, N'Bakery', 40, 24, CAST(N'2026-11-14T13:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-13T13:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (27, 3, N'Dairy', 38, 72, CAST(N'2026-11-16T17:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-13T17:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (28, 10, N'Dairy', 28, 72, CAST(N'2026-11-16T22:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-13T22:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (29, 50, N'Beverages', 56, 168, CAST(N'2026-11-20T23:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-13T23:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (30, 28, N'Beverages', 44, 48, CAST(N'2026-11-16T05:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-14T05:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (31, 10, N'Cooked Meals', 20, 6, CAST(N'2026-11-14T18:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-14T12:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (32, 44, N'Bakery', 20, 36, CAST(N'2026-11-16T01:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-14T13:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (33, 21, N'Beverages', 82, 48, CAST(N'2026-11-17T00:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-15T00:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (34, 10, N'Dairy', 13, 24, CAST(N'2026-11-16T01:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-15T01:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (35, 20, N'Dairy', 24, 72, CAST(N'2026-11-18T09:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-15T09:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (36, 16, N'Dairy', 40, 72, CAST(N'2026-11-18T17:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-15T17:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (37, 69, N'Dairy', 24, 24, CAST(N'2026-11-16T21:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-15T21:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (38, 64, N'Dairy', 48, 72, CAST(N'2026-11-19T00:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-16T00:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (39, 11, N'Fruits & Vegetables', 66, 72, CAST(N'2026-11-19T01:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-16T01:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (40, 16, N'Fruits & Vegetables', 30, 72, CAST(N'2026-11-19T03:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-16T03:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (41, 14, N'Cooked Meals', 21, 4, CAST(N'2026-11-16T09:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-16T05:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (42, 26, N'Desserts', 23, 24, CAST(N'2026-11-17T06:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-16T06:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (43, 51, N'Fruits & Vegetables', 31, 72, CAST(N'2026-11-19T09:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-16T09:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (44, 29, N'Desserts', 30, 48, CAST(N'2026-11-18T11:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-16T11:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (45, 70, N'Cooked Meals', 48, 8, CAST(N'2026-11-16T21:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-16T13:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (46, 31, N'Fruits & Vegetables', 29, 48, CAST(N'2026-11-18T18:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-16T18:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (47, 64, N'Bakery', 43, 36, CAST(N'2026-11-18T14:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-17T02:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (48, 56, N'Fruits & Vegetables', 37, 72, CAST(N'2026-11-20T13:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-17T13:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (49, 54, N'Meat & Poultry', 32, 24, CAST(N'2026-11-18T13:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-17T13:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (50, 66, N'Cooked Meals', 72, 8, CAST(N'2026-11-17T22:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-17T14:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (51, 17, N'Meat & Poultry', 34, 6, CAST(N'2026-11-17T23:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-17T17:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (52, 6, N'Bakery', 27, 12, CAST(N'2026-11-18T08:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-17T20:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (53, 26, N'Beverages', 91, 168, CAST(N'2026-11-24T23:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-17T23:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (54, 20, N'Meat & Poultry', 22, 12, CAST(N'2026-11-18T11:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-17T23:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (55, 32, N'Dairy', 21, 48, CAST(N'2026-11-20T04:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-18T04:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (56, 52, N'Desserts', 36, 12, CAST(N'2026-11-18T21:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-18T09:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (57, 26, N'Cooked Meals', 75, 4, CAST(N'2026-11-18T19:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-18T15:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (58, 12, N'Bakery', 12, 36, CAST(N'2026-11-20T10:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-18T22:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (59, 65, N'Bakery', 28, 24, CAST(N'2026-11-19T23:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-18T23:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (60, 16, N'Fruits & Vegetables', 58, 24, CAST(N'2026-11-19T23:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-18T23:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (61, 68, N'Desserts', 40, 12, CAST(N'2026-11-19T14:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-19T02:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (62, 64, N'Beverages', 86, 48, CAST(N'2026-11-21T05:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-19T05:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (63, 23, N'Fruits & Vegetables', 81, 72, CAST(N'2026-11-22T05:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-19T05:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (64, 45, N'Fruits & Vegetables', 97, 48, CAST(N'2026-11-21T08:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-19T08:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (65, 13, N'Desserts', 21, 48, CAST(N'2026-11-21T11:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-19T11:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (66, 1, N'Meat & Poultry', 29, 12, CAST(N'2026-11-20T02:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-19T14:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (67, 75, N'Dairy', 16, 72, CAST(N'2026-11-22T15:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-19T15:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (68, 61, N'Meat & Poultry', 14, 6, CAST(N'2026-11-20T01:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-19T19:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (69, 56, N'Beverages', 110, 48, CAST(N'2026-11-22T01:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-20T01:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (70, 30, N'Bakery', 24, 12, CAST(N'2026-11-20T18:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-20T06:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (71, 13, N'Bakery', 44, 36, CAST(N'2026-11-21T18:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-20T06:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (72, 19, N'Cooked Meals', 74, 4, CAST(N'2026-11-20T10:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-20T06:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (73, 3, N'Cooked Meals', 80, 8, CAST(N'2026-11-20T14:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-20T06:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (74, 33, N'Desserts', 30, 24, CAST(N'2026-11-21T07:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-20T07:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (75, 69, N'Dairy', 36, 24, CAST(N'2026-11-21T09:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-20T09:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (76, 44, N'Dairy', 16, 24, CAST(N'2026-11-21T10:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-20T10:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (77, 16, N'Meat & Poultry', 23, 12, CAST(N'2026-11-21T01:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-20T13:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (78, 29, N'Cooked Meals', 74, 6, CAST(N'2026-11-20T19:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-20T13:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (79, 51, N'Cooked Meals', 46, 6, CAST(N'2026-11-20T23:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-20T17:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (80, 8, N'Desserts', 27, 48, CAST(N'2026-11-22T22:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-20T22:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (81, 8, N'Cooked Meals', 78, 8, CAST(N'2026-11-21T08:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-21T00:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (82, 30, N'Desserts', 39, 12, CAST(N'2026-11-21T14:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-21T02:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (83, 52, N'Fruits & Vegetables', 81, 48, CAST(N'2026-11-23T06:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-21T06:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (84, 75, N'Meat & Poultry', 21, 24, CAST(N'2026-11-22T11:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-21T11:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (85, 3, N'Dairy', 33, 48, CAST(N'2026-11-23T12:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-21T12:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (86, 67, N'Dairy', 26, 72, CAST(N'2026-11-24T13:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-21T13:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (87, 22, N'Fruits & Vegetables', 40, 48, CAST(N'2026-11-23T16:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-21T16:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (88, 58, N'Fruits & Vegetables', 41, 48, CAST(N'2026-11-23T18:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-21T18:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (89, 12, N'Fruits & Vegetables', 50, 48, CAST(N'2026-11-24T00:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-22T00:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (90, 12, N'Desserts', 36, 24, CAST(N'2026-11-23T00:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-22T00:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (91, 57, N'Bakery', 23, 12, CAST(N'2026-11-22T13:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-22T01:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (92, 40, N'Dairy', 13, 48, CAST(N'2026-11-24T02:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-22T02:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (93, 8, N'Desserts', 28, 48, CAST(N'2026-11-24T03:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-22T03:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (94, 59, N'Fruits & Vegetables', 65, 24, CAST(N'2026-11-23T04:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-22T04:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (95, 73, N'Desserts', 36, 24, CAST(N'2026-11-23T05:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-22T05:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (96, 65, N'Cooked Meals', 27, 6, CAST(N'2026-11-22T20:00:00.000' AS DateTime), N'Delivered', CAST(N'2026-11-22T14:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (97, 36, N'Dairy', 11, 72, CAST(N'2026-11-25T21:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-22T21:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (98, 57, N'Fruits & Vegetables', 28, 72, CAST(N'2026-11-25T21:00:00.000' AS DateTime), N'Picked Up', CAST(N'2026-11-22T21:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (99, 27, N'Dairy', 14, 72, CAST(N'2026-11-25T22:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-22T22:00:00.000' AS DateTime))
GO
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (100, 46, N'Beverages', 79, 72, CAST(N'2026-11-26T00:00:00.000' AS DateTime), N'Expired', CAST(N'2026-11-23T00:00:00.000' AS DateTime))
INSERT [dbo].[Donations] ([Id], [RestaurantId], [FoodCategory], [Quantity], [ShelfLifeHours], [ExpiryTime], [Status], [CreatedAt]) VALUES (101, 78, N'Dairy', 50, 24, CAST(N'2026-11-30T18:30:43.980' AS DateTime), N'Delivered', CAST(N'2026-11-29T18:30:43.980' AS DateTime))
SET IDENTITY_INSERT [dbo].[Donations] OFF
GO
SET IDENTITY_INSERT [dbo].[Notifications] ON 

INSERT [dbo].[Notifications] ([Id], [UserId], [Message], [IsRead], [CreatedAt]) VALUES (1, 105, N'Your donation #101 has been picked up by a volunteer.', 0, CAST(N'2026-11-29T18:40:21.957' AS DateTime))
INSERT [dbo].[Notifications] ([Id], [UserId], [Message], [IsRead], [CreatedAt]) VALUES (2, 105, N'Your donation #101 has been delivered successfully.', 0, CAST(N'2026-11-29T18:43:03.903' AS DateTime))
INSERT [dbo].[Notifications] ([Id], [UserId], [Message], [IsRead], [CreatedAt]) VALUES (3, 104, N'Donation #101 has been delivered to your charity.', 0, CAST(N'2026-11-29T18:43:03.903' AS DateTime))
SET IDENTITY_INSERT [dbo].[Notifications] OFF
GO
SET IDENTITY_INSERT [dbo].[Predictions] ON 

INSERT [dbo].[Predictions] ([Id], [RestaurantId], [PredictionDate], [PredictedSurplus], [Confidence], [CreatedAt]) VALUES (1, 78, CAST(N'2026-11-29' AS Date), 14, NULL, CAST(N'2026-11-29T17:51:02.760' AS DateTime))
SET IDENTITY_INSERT [dbo].[Predictions] OFF
GO
SET IDENTITY_INSERT [dbo].[Restaurants] ON 

INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (1, 1, 10, 590, 56, N'TYPE_B', CAST(6.30 AS Decimal(5, 2)), N'Carrefour Maadi', N'Supermarket', N'Cairo', N'Maadi City Centre, Ring Road, Maadi, Cairo, Egypt', CAST(29.982230 AS Decimal(9, 6)), CAST(31.316170 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (2, 2, 11, 679, 56, N'TYPE_A', CAST(3.70 AS Decimal(5, 2)), N'GreenHouse Compact', N'Supermarket', N'Cairo', N'Near Abaza Square, Heliopolis, Cairo, Egypt', CAST(30.104720 AS Decimal(9, 6)), CAST(31.319840 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (3, 3, 13, 590, 56, N'TYPE_B', CAST(6.70 AS Decimal(5, 2)), N'Fathalla Market - Saeed Street', N'Supermarket', N'Tanta', N'71 Saeed Street, Tanta, Gharbia, Egypt', CAST(30.797953 AS Decimal(9, 6)), CAST(31.001377 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (4, 4, 14, 654, 56, N'TYPE_C', CAST(2.70 AS Decimal(5, 2)), N'Zahrat Al-Madaen Supermarket', N'Supermarket', N'Mansoura', N'El Nakhla Street, Mansoura Qism 2, Dakahlia, Egypt', CAST(31.035063 AS Decimal(9, 6)), CAST(31.374422 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (5, 5, 17, 517, 56, N'TYPE_A', CAST(3.20 AS Decimal(5, 2)), N'Al-Farouk Grocery Store', N'Supermarket', N'Mansoura', N'Abdel Salam Aref Street, Mansoura Qism 2, Dakahlia, Egypt', CAST(31.037313 AS Decimal(9, 6)), CAST(31.385797 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (6, 6, 20, 522, 56, N'TYPE_A', CAST(4.00 AS Decimal(5, 2)), N'ABA Supermarket', N'Supermarket', N'Cairo', N'Near Hasabo International Hospital, Nasr City, Cairo, Egypt', CAST(30.065770 AS Decimal(9, 6)), CAST(31.349490 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (7, 7, 23, 698, 23, N'TYPE_A', CAST(3.40 AS Decimal(5, 2)), N'Carrefour Tanta - Orouba Mall', N'Supermarket', N'Tanta', N'Orouba Mall, Tanta - Al Mahallah Al Kubra Road, Tanta, Gharbia, Egypt', CAST(30.803940 AS Decimal(9, 6)), CAST(31.022770 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (8, 8, 24, 614, 85, N'TYPE_B', CAST(3.60 AS Decimal(5, 2)), N'OLeTsa Cafe', N'Restaurant', N'Mansoura', N'Mansoura Qism 2, Dakahlia, Egypt', CAST(31.030663 AS Decimal(9, 6)), CAST(31.389984 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (9, 9, 26, 515, 77, N'TYPE_C', CAST(3.00 AS Decimal(5, 2)), N'Fares Seafood and Grill', N'Restaurant', N'Suez', N'Suez - Ain El Sokhna Road, Suez, Suez Governorate, Egypt', CAST(29.958800 AS Decimal(9, 6)), CAST(32.559000 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (10, 10, 27, 713, 85, N'TYPE_A', CAST(4.50 AS Decimal(5, 2)), N'Aroset El-Bahr Seafood Restaurant', N'Restaurant', N'Suez', N'New Suez Corniche, Suez, Suez Governorate, Egypt', CAST(29.966200 AS Decimal(9, 6)), CAST(32.548800 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (11, 11, 29, 526, 34, N'TYPE_C', CAST(4.00 AS Decimal(5, 2)), N'Bakery & Pastry Sigad', N'Bakery', N'Kafr El Sheikh', N'4W5J+G59, Qism Kafr El-Shaikh, Kafr El Sheikh Governorate, Egypt', CAST(31.108788 AS Decimal(9, 6)), CAST(30.930484 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (12, 12, 30, 604, 56, N'TYPE_A', CAST(3.50 AS Decimal(5, 2)), N'Fathalla Market - Emaar Mall', N'Supermarket', N'Tanta', N'Emaar Mall, Tanta, Gharbia, Egypt', CAST(30.797820 AS Decimal(9, 6)), CAST(31.007640 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (13, 13, 32, 526, 34, N'TYPE_A', CAST(3.80 AS Decimal(5, 2)), N'Samir Pastry Restaurant', N'Restaurant', N'Marsa Matruh', N'El-Tahrir Street, Marsa Matruh, Matruh Governorate, Egypt', CAST(31.354400 AS Decimal(9, 6)), CAST(27.237700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (14, 14, 34, 615, 34, N'TYPE_B', CAST(4.20 AS Decimal(5, 2)), N'Carrefour Ismailia', N'Supermarket', N'Ismailia', N'Off Umm Kulthum Street, Ismailia, Egypt', CAST(30.576113 AS Decimal(9, 6)), CAST(32.261672 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (15, 15, 36, 517, 56, N'TYPE_B', CAST(4.40 AS Decimal(5, 2)), N'Fathalla Market - Sidi Gaber', N'Supermarket', N'Alexandria', N'Mustafa Kamel Road, Sidi Gaber, Alexandria, Egypt', CAST(31.246159 AS Decimal(9, 6)), CAST(29.991772 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (16, 16, 39, 526, 34, N'TYPE_C', CAST(3.80 AS Decimal(5, 2)), N'Uno Pizza', N'Restaurant', N'Marsa Matruh', N'Al-Ratab Street, near the old cinema, Marsa Matruh, Matruh Governorate, Egypt', CAST(31.354900 AS Decimal(9, 6)), CAST(27.237100 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (17, 17, 41, 590, 56, N'TYPE_C', CAST(1.90 AS Decimal(5, 2)), N'Emad El-Deen Market', N'Supermarket', N'Kafr El Sheikh', N'Tax Street (شارع الضرائب), Kafr El Sheikh, Egypt', CAST(31.112986 AS Decimal(9, 6)), CAST(30.939650 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (18, 18, 42, 561, 77, N'TYPE_B', CAST(3.90 AS Decimal(5, 2)), N'Alfanar Seafood Restaurant', N'Restaurant', N'Ismailia', N'El-Gomhoreya Street, Ismailia, Egypt', CAST(30.581510 AS Decimal(9, 6)), CAST(32.269780 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (19, 19, 43, 590, 56, N'TYPE_A', CAST(5.10 AS Decimal(5, 2)), N'Bakery 43', N'Bakery', N'Cairo', NULL, CAST(30.048400 AS Decimal(9, 6)), CAST(31.239700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (20, 20, 50, 556, 77, N'TYPE_A', CAST(4.80 AS Decimal(5, 2)), N'Kero Store', N'Supermarket', N'Ismailia', N'Ismailia, Egypt', CAST(30.612003 AS Decimal(9, 6)), CAST(32.265151 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (21, 21, 51, 638, 56, N'TYPE_A', CAST(7.00 AS Decimal(5, 2)), N'Kayan Bakery & Pastry', N'Bakery', N'Kafr El Sheikh', N'Obad El-Rahman Street, Kafr El Sheikh, Egypt', CAST(31.109170 AS Decimal(9, 6)), CAST(30.934110 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (22, 22, 52, 685, 56, N'TYPE_B', CAST(5.60 AS Decimal(5, 2)), N'Supermarket 52', N'Supermarket', N'Mansoura', NULL, CAST(31.040900 AS Decimal(9, 6)), CAST(31.374500 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (23, 23, 53, 590, 56, N'TYPE_A', CAST(3.80 AS Decimal(5, 2)), N'Alex Market - Tanis Branch', N'Supermarket', N'Alexandria', N'134 Zakaria Ghoneim Street, Ibrahimia Bahri, Alexandria, Egypt', CAST(31.218200 AS Decimal(9, 6)), CAST(29.927870 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (24, 24, 55, 647, 56, N'TYPE_C', CAST(2.00 AS Decimal(5, 2)), N'Metro Supermarket - Gleem', N'Supermarket', N'Alexandria', N'Near Royal Jewellery Museum, Gleem, Alexandria, Egypt', CAST(31.239740 AS Decimal(9, 6)), CAST(29.965690 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (25, 25, 57, 541, 77, N'TYPE_C', CAST(2.80 AS Decimal(5, 2)), N'Supermarket 57', N'Supermarket', N'Tanta', NULL, CAST(30.782500 AS Decimal(9, 6)), CAST(31.002400 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (26, 26, 58, 695, 77, N'TYPE_C', CAST(3.80 AS Decimal(5, 2)), N'Bakery 58', N'Bakery', N'Cairo', NULL, CAST(30.042400 AS Decimal(9, 6)), CAST(31.239700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (27, 27, 59, 456, 56, N'TYPE_A', CAST(4.20 AS Decimal(5, 2)), N'Restaurant 59', N'Restaurant', N'Alexandria', NULL, CAST(31.200100 AS Decimal(9, 6)), CAST(29.924700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (28, 28, 61, 473, 77, N'TYPE_A', CAST(4.50 AS Decimal(5, 2)), N'Restaurant 61', N'Restaurant', N'Alexandria', NULL, CAST(31.202100 AS Decimal(9, 6)), CAST(29.912700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (29, 29, 64, 553, 77, N'TYPE_A', CAST(4.40 AS Decimal(5, 2)), N'Gilani Super Market', N'Supermarket', N'Menoufia', N'El Galaa Street, near Shebin El-Kom Sports Stadium, Shebin El-Kom, Menoufia, Egypt', CAST(30.564838 AS Decimal(9, 6)), CAST(31.007984 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (30, 30, 65, 602, 34, N'TYPE_A', CAST(4.80 AS Decimal(5, 2)), N'Restaurant 65', N'Restaurant', N'Alexandria', NULL, CAST(31.196100 AS Decimal(9, 6)), CAST(29.916700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (31, 31, 66, 648, 34, N'TYPE_A', CAST(4.10 AS Decimal(5, 2)), N'Supermarket 66', N'Supermarket', N'Tanta', NULL, CAST(30.784500 AS Decimal(9, 6)), CAST(31.000400 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (32, 32, 67, 638, 56, N'TYPE_B', CAST(7.00 AS Decimal(5, 2)), N'Supermarket 67', N'Supermarket', N'Tanta', NULL, CAST(30.786500 AS Decimal(9, 6)), CAST(31.002400 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (33, 33, 68, 676, 34, N'TYPE_B', CAST(4.10 AS Decimal(5, 2)), N'Restaurant 68', N'Restaurant', N'Mansoura', NULL, CAST(31.042900 AS Decimal(9, 6)), CAST(31.382500 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (34, 34, 72, 638, 56, N'TYPE_C', CAST(3.90 AS Decimal(5, 2)), N'Delta Market', N'Supermarket', N'Menoufia', N'Gamal Abdel Nasser Street, Shebin El-Kom, Menoufia, Egypt', CAST(30.565813 AS Decimal(9, 6)), CAST(31.011172 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (35, 35, 73, 576, 34, N'TYPE_A', CAST(4.00 AS Decimal(5, 2)), N'Supermarket 73', N'Supermarket', N'Alexandria', NULL, CAST(31.196100 AS Decimal(9, 6)), CAST(29.912700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (36, 36, 74, 702, 35, N'TYPE_A', CAST(2.80 AS Decimal(5, 2)), N'Restaurant 74', N'Restaurant', N'Cairo', NULL, CAST(30.042400 AS Decimal(9, 6)), CAST(31.231700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (37, 37, 75, 651, 77, N'TYPE_B', CAST(4.70 AS Decimal(5, 2)), N'Bakery 75', N'Bakery', N'Alexandria', NULL, CAST(31.200100 AS Decimal(9, 6)), CAST(29.916700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (38, 38, 76, 614, 85, N'TYPE_A', CAST(3.00 AS Decimal(5, 2)), N'Restaurant 76', N'Restaurant', N'Tanta', NULL, CAST(30.788500 AS Decimal(9, 6)), CAST(31.000400 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (39, 39, 77, 676, 34, N'TYPE_A', CAST(3.80 AS Decimal(5, 2)), N'Supermarket 77', N'Supermarket', N'Tanta', NULL, CAST(30.790500 AS Decimal(9, 6)), CAST(31.002400 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (40, 40, 80, 604, 56, N'TYPE_C', CAST(5.10 AS Decimal(5, 2)), N'Bakery 80', N'Bakery', N'Aswan', NULL, CAST(24.084900 AS Decimal(9, 6)), CAST(32.903800 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (41, 41, 81, 526, 34, N'TYPE_A', CAST(4.00 AS Decimal(5, 2)), N'Bakery 81', N'Bakery', N'Alexandria', NULL, CAST(31.198100 AS Decimal(9, 6)), CAST(29.924700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (42, 42, 83, 659, 77, N'TYPE_A', CAST(5.30 AS Decimal(5, 2)), N'Bakery 83', N'Bakery', N'Mansoura', NULL, CAST(31.040900 AS Decimal(9, 6)), CAST(31.372500 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (43, 43, 86, 699, 85, N'TYPE_C', CAST(4.00 AS Decimal(5, 2)), N'Restaurant 86', N'Restaurant', N'Mansoura', NULL, CAST(31.042900 AS Decimal(9, 6)), CAST(31.374500 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (44, 44, 88, 526, 34, N'TYPE_A', CAST(4.10 AS Decimal(5, 2)), N'Bakery 88', N'Bakery', N'Tanta', NULL, CAST(30.790500 AS Decimal(9, 6)), CAST(30.998400 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (45, 45, 89, 703, 56, N'TYPE_A', CAST(4.80 AS Decimal(5, 2)), N'Super Market Jalhoum', N'Supermarket', N'Menoufia', N'Qism Shebeen El-Kom, Shebin El-Kom, Menoufia, Egypt', CAST(30.554413 AS Decimal(9, 6)), CAST(31.012484 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (46, 46, 91, 590, 56, N'TYPE_C', CAST(0.90 AS Decimal(5, 2)), N'Supermarket 91', N'Supermarket', N'Tanta', NULL, CAST(30.784500 AS Decimal(9, 6)), CAST(31.002400 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (47, 47, 92, 526, 34, N'TYPE_C', CAST(2.90 AS Decimal(5, 2)), N'Restaurant 92', N'Restaurant', N'Aswan', NULL, CAST(24.088900 AS Decimal(9, 6)), CAST(32.903800 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (48, 48, 93, 461, 34, N'TYPE_A', CAST(3.90 AS Decimal(5, 2)), N'Restaurant 93', N'Restaurant', N'Alexandria', NULL, CAST(31.202100 AS Decimal(9, 6)), CAST(29.924700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (49, 49, 94, 632, 34, N'TYPE_C', CAST(3.60 AS Decimal(5, 2)), N'Restaurant 94', N'Restaurant', N'Alexandria', NULL, CAST(31.204100 AS Decimal(9, 6)), CAST(29.912700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (50, 50, 97, 628, 77, N'TYPE_A', CAST(4.60 AS Decimal(5, 2)), N'Bakery 97', N'Bakery', N'Cairo', NULL, CAST(30.040400 AS Decimal(9, 6)), CAST(31.231700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (51, 51, 99, 596, 71, N'TYPE_A', CAST(4.50 AS Decimal(5, 2)), N'Bakery 99', N'Bakery', N'Tanta', NULL, CAST(30.784500 AS Decimal(9, 6)), CAST(30.998400 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (52, 52, 101, 699, 85, N'TYPE_C', CAST(2.80 AS Decimal(5, 2)), N'Bakery 101', N'Bakery', N'Alexandria', NULL, CAST(31.200100 AS Decimal(9, 6)), CAST(29.918700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (53, 53, 102, 593, 77, N'TYPE_A', CAST(2.80 AS Decimal(5, 2)), N'Restaurant 102', N'Restaurant', N'Giza', NULL, CAST(29.989000 AS Decimal(9, 6)), CAST(31.213800 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (54, 54, 104, 647, 56, N'TYPE_A', CAST(4.50 AS Decimal(5, 2)), N'Restaurant 104', N'Restaurant', N'Alexandria', NULL, CAST(31.204100 AS Decimal(9, 6)), CAST(29.922700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (55, 55, 106, 675, 34, N'TYPE_A', CAST(4.00 AS Decimal(5, 2)), N'Restaurant 106', N'Restaurant', N'Giza', NULL, CAST(29.983000 AS Decimal(9, 6)), CAST(31.217800 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (56, 56, 108, 579, 56, N'TYPE_B', CAST(4.40 AS Decimal(5, 2)), N'Supermarket 108', N'Supermarket', N'Tanta', NULL, CAST(30.784500 AS Decimal(9, 6)), CAST(30.994400 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (57, 57, 109, 599, 56, N'TYPE_A', CAST(3.60 AS Decimal(5, 2)), N'Supermarket 109', N'Supermarket', N'Aswan', NULL, CAST(24.088900 AS Decimal(9, 6)), CAST(32.895800 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (58, 58, 110, 485, 77, N'TYPE_A', CAST(3.80 AS Decimal(5, 2)), N'Restaurant 110', N'Restaurant', N'Tanta', NULL, CAST(30.788500 AS Decimal(9, 6)), CAST(30.998400 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (59, 59, 113, 680, 77, N'TYPE_C', CAST(4.00 AS Decimal(5, 2)), N'Bakery 113', N'Bakery', N'Alexandria', NULL, CAST(31.204100 AS Decimal(9, 6)), CAST(29.918700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (60, 60, 124, 590, 56, N'TYPE_C', CAST(4.00 AS Decimal(5, 2)), N'Restaurant 124', N'Restaurant', N'Alexandria', NULL, CAST(31.196100 AS Decimal(9, 6)), CAST(29.920700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (61, 61, 126, 577, 56, N'TYPE_A', CAST(2.70 AS Decimal(5, 2)), N'Restaurant 126', N'Restaurant', N'Cairo', NULL, CAST(30.042400 AS Decimal(9, 6)), CAST(31.239700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (62, 62, 129, 593, 77, N'TYPE_A', CAST(3.90 AS Decimal(5, 2)), N'Restaurant 129', N'Restaurant', N'Tanta', NULL, CAST(30.786500 AS Decimal(9, 6)), CAST(31.006400 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (63, 63, 132, 522, 56, N'TYPE_A', CAST(3.90 AS Decimal(5, 2)), N'Restaurant 132', N'Restaurant', N'Giza', NULL, CAST(29.989000 AS Decimal(9, 6)), CAST(31.205800 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (64, 64, 137, 590, 56, N'TYPE_A', CAST(4.40 AS Decimal(5, 2)), N'Restaurant 137', N'Restaurant', N'Mansoura', NULL, CAST(31.044900 AS Decimal(9, 6)), CAST(31.374500 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (65, 65, 139, 693, 34, N'TYPE_C', CAST(2.80 AS Decimal(5, 2)), N'Restaurant 139', N'Restaurant', N'Aswan', NULL, CAST(24.084900 AS Decimal(9, 6)), CAST(32.897800 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (66, 66, 143, 562, 77, N'TYPE_B', CAST(3.80 AS Decimal(5, 2)), N'Restaurant 143', N'Restaurant', N'Giza', NULL, CAST(29.985000 AS Decimal(9, 6)), CAST(31.211800 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (67, 67, 145, 620, 77, N'TYPE_A', CAST(3.90 AS Decimal(5, 2)), N'Restaurant 145', N'Restaurant', N'Tanta', NULL, CAST(30.786500 AS Decimal(9, 6)), CAST(31.002400 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (68, 68, 146, 526, 34, N'TYPE_B', CAST(5.00 AS Decimal(5, 2)), N'Restaurant 146', N'Restaurant', N'Alexandria', NULL, CAST(31.202100 AS Decimal(9, 6)), CAST(29.922700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (69, 69, 149, 478, 77, N'TYPE_A', CAST(2.40 AS Decimal(5, 2)), N'Bakery 149', N'Bakery', N'Giza', NULL, CAST(29.991000 AS Decimal(9, 6)), CAST(31.217800 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (70, 70, 152, 576, 34, N'TYPE_B', CAST(4.00 AS Decimal(5, 2)), N'Restaurant 152', N'Restaurant', N'Cairo', NULL, CAST(30.040400 AS Decimal(9, 6)), CAST(31.229700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (71, 71, 153, 590, 56, N'TYPE_A', CAST(3.90 AS Decimal(5, 2)), N'Bakery 153', N'Bakery', N'Alexandria', NULL, CAST(31.198100 AS Decimal(9, 6)), CAST(29.914700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (72, 72, 157, 609, 93, N'TYPE_A', CAST(4.10 AS Decimal(5, 2)), N'Restaurant 157', N'Restaurant', N'Alexandria', NULL, CAST(31.200100 AS Decimal(9, 6)), CAST(29.916700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (73, 73, 161, 658, 34, N'TYPE_B', CAST(3.90 AS Decimal(5, 2)), N'Supermarket 161', N'Supermarket', N'Cairo', NULL, CAST(30.046400 AS Decimal(9, 6)), CAST(31.235700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (74, 74, 162, 526, 34, N'TYPE_C', CAST(2.00 AS Decimal(5, 2)), N'Bakery 162', N'Bakery', N'Tanta', NULL, CAST(30.790500 AS Decimal(9, 6)), CAST(31.002400 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (75, 75, 174, 700, 56, N'TYPE_A', CAST(7.00 AS Decimal(5, 2)), N'Bakery 174', N'Bakery', N'Aswan', NULL, CAST(24.084900 AS Decimal(9, 6)), CAST(32.903800 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (76, 76, 177, 683, 56, N'TYPE_A', CAST(3.40 AS Decimal(5, 2)), N'Supermarket 177', N'Supermarket', N'Alexandria', NULL, CAST(31.198100 AS Decimal(9, 6)), CAST(29.924700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (77, 77, 186, 649, 34, N'TYPE_A', CAST(3.40 AS Decimal(5, 2)), N'Restaurant 186', N'Restaurant', N'Alexandria', NULL, CAST(31.200100 AS Decimal(9, 6)), CAST(29.912700 AS Decimal(9, 6)))
INSERT [dbo].[Restaurants] ([Id], [UserId], [CenterId], [CityCode], [RegionCode], [CenterType], [OpArea], [Name], [SourceType], [City], [Address], [Latitude], [Longitude]) VALUES (78, 105, NULL, NULL, NULL, NULL, NULL, N'Test Restaurant Tanta', N'Restaurant', N'Tanta', N'Tanta Railway Station area', CAST(30.786500 AS Decimal(9, 6)), CAST(31.000400 AS Decimal(9, 6)))
SET IDENTITY_INSERT [dbo].[Restaurants] OFF
GO
SET IDENTITY_INSERT [dbo].[Users] ON 

INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (1, N'Supermarket 10', N'restaurant1@foodrescue.test', N'AQAAAAIAAYagAAAAEMPMTvjwlYJIHho1qr1Q1Espi/tns5SdpofMPXJo4s/CxhGJthTNZ/ZXd1r9TxkCMg==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (2, N'Supermarket 11', N'restaurant2@foodrescue.test', N'AQAAAAIAAYagAAAAEAeDxNu+W2RLFhmOmbFkLW5qaii2AFGp25js6E2xBY1ywxLGFF2332AQQ0xYBP02ZQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (3, N'Supermarket 13', N'restaurant3@foodrescue.test', N'AQAAAAIAAYagAAAAEIooDiCPMgxXNOJ1yEyLefjX8uqyvBucS5Pjiyv12kyeHd9VkkMYnTPncewLFF3IQQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (4, N'Restaurant 14', N'restaurant4@foodrescue.test', N'AQAAAAIAAYagAAAAEBgdNJixRCRajhwsXdqysUhVv9yvVK0QyJufLTApVOzcyQU+VG/xLoJRh7MeBRFvug==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (5, N'Restaurant 17', N'restaurant5@foodrescue.test', N'AQAAAAIAAYagAAAAEC+xDOwmLYhnT5QOfx+ZqVk04bE5GCC6PWcoqiEdEbK1SusF+zpxCG832JglW7yDwQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (6, N'Supermarket 20', N'restaurant6@foodrescue.test', N'AQAAAAIAAYagAAAAEGCoIQh2D8IQUGYXmf9j6wYve5JkFuM522z1tUFpvdzILXf2SNDeJIeJRX1ZczqLfA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (7, N'Supermarket 23', N'restaurant7@foodrescue.test', N'AQAAAAIAAYagAAAAEF0sAR2Rr8XzIuQ4MO6EJziDpBwi9xoJyrdI/4szCoEPhE8y3/DqO5Bl0LOd0Hk8Ug==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (8, N'Restaurant 24', N'restaurant8@foodrescue.test', N'AQAAAAIAAYagAAAAEOYAPij4T0cd7EgfOKZqEdIwsrIEua5/xC9nuYTrwYvQnU72xzVs1aqwGGXVkTj/FQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (9, N'Restaurant 26', N'restaurant9@foodrescue.test', N'AQAAAAIAAYagAAAAEOC5i2dIy4ZACIExoPX1nUmt0gk9E84whVmn8WGslEO5nvBVZeu5yP4WOL82RkRgNQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (10, N'Restaurant 27', N'restaurant10@foodrescue.test', N'AQAAAAIAAYagAAAAEImEB/6G9YPjGdGTMLKigwu6iv7pvdrz9+At4GhtIqlOWu05Ijv2SybZyD4XqsZgAQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (11, N'Bakery 29', N'restaurant11@foodrescue.test', N'AQAAAAIAAYagAAAAEDIOAbSw4afrcm1YrPfVr3tc1jgUnDmq2zU52VIMsafvKj85jZmQew3udvXHzy/3zw==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (12, N'Bakery 30', N'restaurant12@foodrescue.test', N'AQAAAAIAAYagAAAAED7ZNZHrAcpZ8D4f0/RxXqLxTWzcvPawNwdhdpOgskzLTF/jimO/zboji5Rf7ScxYA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (13, N'Restaurant 32', N'restaurant13@foodrescue.test', N'AQAAAAIAAYagAAAAEPqZTV8TUJGafGpt42M4+P8hUcBS9GAWEeWOK9dsmMfk+znvXPhK/Gf9syfz2lBQjA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (14, N'Supermarket 34', N'restaurant14@foodrescue.test', N'AQAAAAIAAYagAAAAEFG4Ze7lYnyqZB4wRL5flSS6ghBZp+D5UV6nb1RKgzkz24SdyUXHn95rYYDXdkqW1Q==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (15, N'Restaurant 36', N'restaurant15@foodrescue.test', N'AQAAAAIAAYagAAAAECV7jI4IfghZcMA0SYh1OQ7aUlzDncP7m5zytniDGYfCUZpFz2biMhjCqNdkbmcrDA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (16, N'Restaurant 39', N'restaurant16@foodrescue.test', N'AQAAAAIAAYagAAAAEAxj0+SVzDyRPX7c4h0/IzNpBS/bRz67zSBK63aXkJkYH+XgtuWM/2MjFNKoaq4IBQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (17, N'Restaurant 41', N'restaurant17@foodrescue.test', N'AQAAAAIAAYagAAAAEJEcftOe+7GKbxwTdPLLODe/l+5P9hyJ53GVETxh3CGrG2ZgUBa6uY2K1zAWJHuYBA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (18, N'Restaurant 42', N'restaurant18@foodrescue.test', N'AQAAAAIAAYagAAAAEBuuZDBrFuKw57W1DGXOCT3mTi2xTpeynMJxJLwSZtYKa5sHThy1AgE8LGcyRvU9LQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (19, N'Bakery 43', N'restaurant19@foodrescue.test', N'AQAAAAIAAYagAAAAEM/4EbTUiciLkvb9teo5i8y1htSZTEGlVLv/FxLUmvoXFna1Y3f/gjgHXyVmD+RQrg==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (20, N'Supermarket 50', N'restaurant20@foodrescue.test', N'AQAAAAIAAYagAAAAEMtCBoP5xZ1bianyHCojY9PTrkyjynp9EGNDpu9DbaFRscJvTL/3QWxGLwZ6YosR/A==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (21, N'Restaurant 51', N'restaurant21@foodrescue.test', N'AQAAAAIAAYagAAAAEDAZg9X2ikGGbO103ypHpyCDA1Y8w7Au/mOjMNb/sQ01EN++oXdxF5u8UHYdEE4UNw==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (22, N'Supermarket 52', N'restaurant22@foodrescue.test', N'AQAAAAIAAYagAAAAEAh3qlo3TNAz/cZXKia1n7Rq+aCzBT9SXvf6jZau7LyQ6yl6oh+7+frrx4V+W/YTng==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (23, N'Restaurant 53', N'restaurant23@foodrescue.test', N'AQAAAAIAAYagAAAAEMRPZGcCmlMYvhaybG007l/YzcOIODnkbDtKxkj4/iZFxXBelY6jsaw+8/zjPMBTqA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (24, N'Supermarket 55', N'restaurant24@foodrescue.test', N'AQAAAAIAAYagAAAAEEZdOPnZ9ACHl98UMEB66lECvgY6i6+V/QR0J++KOjOoEAhZ/brQhOWHgSc1NnP84Q==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (25, N'Supermarket 57', N'restaurant25@foodrescue.test', N'AQAAAAIAAYagAAAAEFecroDeeP1UTWpWuZq2X4oYDb5N9PwcXd1MRCiwnjA2pBiQNJhbgyhoSFuNTCBxNQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (26, N'Bakery 58', N'restaurant26@foodrescue.test', N'AQAAAAIAAYagAAAAEOHvo+CHudF3QC19JCzJ0sNWwInW1fWX8cx+yht9dyjhs3OTnNOWlmbAftIeIGgGGQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (27, N'Restaurant 59', N'restaurant27@foodrescue.test', N'AQAAAAIAAYagAAAAEF/iA4nV44jICi5PPpKd8hvNKuSXadK2Vunt5bwV62KTnbrUXw9ciIAX5U8dgnCQWg==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (28, N'Restaurant 61', N'restaurant28@foodrescue.test', N'AQAAAAIAAYagAAAAEMkKnmstrkswGqjBQOWBnFbwjtgh4sxP18/nOE6vUiU+Elyp4wzyf1GGpfitp5JP5w==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (29, N'Restaurant 64', N'restaurant29@foodrescue.test', N'AQAAAAIAAYagAAAAEJBargtcv8PmvmznNyrdzqbNJXiRPoaF2MSHl53Y/g2hcXRvMSvXaaOZr4eM0/7cJA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (30, N'Restaurant 65', N'restaurant30@foodrescue.test', N'AQAAAAIAAYagAAAAEG0wXWJaFvdwkZQF9NfR1RnbnLvb9YZDLVyD96WAuFvGdL4lw0rgaMa1q5wXgRHFIQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (31, N'Supermarket 66', N'restaurant31@foodrescue.test', N'AQAAAAIAAYagAAAAEF0tDT8XkbFxmZ3W/TxEc9EMCQG5W9QAmqQ8REqV79gPau+1vkPpfiKrlX+uVVE9cg==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (32, N'Supermarket 67', N'restaurant32@foodrescue.test', N'AQAAAAIAAYagAAAAEKF+qJQ8y/jDfVYaZDd7UHnmUsn7ATSWu2MUIUUBN+7MHX79aebvC7tvOjrcJSyNDw==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (33, N'Restaurant 68', N'restaurant33@foodrescue.test', N'AQAAAAIAAYagAAAAEMJwn8D5lGHiSC7FR7g5IlqbBKPTA3klObKBPFruxtgMi8CimKxXDzOFke4SlLzICQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (34, N'Restaurant 72', N'restaurant34@foodrescue.test', N'AQAAAAIAAYagAAAAEB4zw0K/6AsO/5edi0MeVKAyZi57rAklln4hRCwA7xcwc16XiVUFCUwaJZv/Hiw5qA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (35, N'Supermarket 73', N'restaurant35@foodrescue.test', N'AQAAAAIAAYagAAAAEHbeKKFKRxHkFYUf2wd9altAp9EFg6hq+TzQaCMFh4JM7GJYXi7Wbeq6e9XDMDdNYQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (36, N'Restaurant 74', N'restaurant36@foodrescue.test', N'AQAAAAIAAYagAAAAEEztEZLPqSMXDtPKWAOkKAL9BqjF0iubbdAVTFH+iW1a37k8nwItV6pAb9FREySRxg==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (37, N'Bakery 75', N'restaurant37@foodrescue.test', N'AQAAAAIAAYagAAAAEFediPnYq3zGxi33PkVMt+KHbKn1jPjRNs7CpQfCFfKNQ+zWeg6+mARkwvb7Vei3Tw==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (38, N'Restaurant 76', N'restaurant38@foodrescue.test', N'AQAAAAIAAYagAAAAECQA7QkCQPSa8rQdsnvLS1qm3DX45MwjVXYrzzy9MYpgrZ1vC6hsFVpToVBwL0VWSw==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (39, N'Supermarket 77', N'restaurant39@foodrescue.test', N'AQAAAAIAAYagAAAAENpESk5nB7BrrA7uMSEAykdMjtkiLgDw70BR63ROX1nl/+5/UTAcp+4z5p2atAz7SA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (40, N'Bakery 80', N'restaurant40@foodrescue.test', N'AQAAAAIAAYagAAAAEDtjFN0yDNx2Oljqi6mypMyinaBr/JYlZ4jHhowOYD76kcHCHz5gE4mbPWGFWEw9mA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (41, N'Bakery 81', N'restaurant41@foodrescue.test', N'AQAAAAIAAYagAAAAED648JI5h1+mNSMWczDMky6q7lOcrxlKaWgxGQnrRTASvZbG/rhksuvrCGeC0OEG/Q==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (42, N'Bakery 83', N'restaurant42@foodrescue.test', N'AQAAAAIAAYagAAAAEKpsp1NwqHrXuciJpLaKCVqZU4akpsyAaa9RibTYT8GopTXTGfbWibZFQc4/zkXwTw==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (43, N'Restaurant 86', N'restaurant43@foodrescue.test', N'AQAAAAIAAYagAAAAEMUJ8spWuGkCYCRdZztWajiHDjy5eSIAlg+XAP8oVh1BUMre9zMMmZuJ6pB6QkAmzQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (44, N'Bakery 88', N'restaurant44@foodrescue.test', N'AQAAAAIAAYagAAAAEA+g20tXGHeFmjNhE5jjpj7SoyTWRi4iPkdp8XQpaVeTKo4yGGzmUSI/k7gTqNYnLg==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (45, N'Supermarket 89', N'restaurant45@foodrescue.test', N'AQAAAAIAAYagAAAAEGwle1N/C9AKbpfnJJ7chujFQ7yog76FcRz15sK9liydQ3kIc1MlXzFlwkdb8HcosA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (46, N'Supermarket 91', N'restaurant46@foodrescue.test', N'AQAAAAIAAYagAAAAECZU2x4C7RlaVHWVS3puFq50yNo+cSepVLbfb1dOVvouvd6YdDRm96NM/5Y/usQg7w==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (47, N'Restaurant 92', N'restaurant47@foodrescue.test', N'AQAAAAIAAYagAAAAEMEmd8YhXwi0cO/ZdTm/HtAQnN65Qkjc1xeVKwhTmGmgG/JERYOpTQjeDxHyhWgPOQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (48, N'Restaurant 93', N'restaurant48@foodrescue.test', N'AQAAAAIAAYagAAAAEN4QKyQ7eskEgBMlZYjpdxpaiG7kgKugBlQ20VEK0A0P88C2ldz8YmTRakvuqizfvA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (49, N'Restaurant 94', N'restaurant49@foodrescue.test', N'AQAAAAIAAYagAAAAEEBFoa3Tukt7krmCulY1OTvlLHnyCabOulG0I3r/D6EH5MHBZ58LH/LT86Ll7S+tdg==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (50, N'Bakery 97', N'restaurant50@foodrescue.test', N'AQAAAAIAAYagAAAAEEPhqfVySFgM7rYhV8191ArrN6h67qYgZnpJrlfX7dpAVxHocNtYt7PXEpf/RUv1kQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (51, N'Bakery 99', N'restaurant51@foodrescue.test', N'AQAAAAIAAYagAAAAECMbj57zUAZRbMCuZwsJk0XoqzO3qk7Ou32+Uf2Owkgl+a3VS9zXnxfrOExJ3+E9ng==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (52, N'Bakery 101', N'restaurant52@foodrescue.test', N'AQAAAAIAAYagAAAAED01dhGMfAhI9MsPVBZpCXC32PkH6lmnUyPZH/Kokt9I0mwdNbI1v34pZP5QIv1QLw==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (53, N'Restaurant 102', N'restaurant53@foodrescue.test', N'AQAAAAIAAYagAAAAEIR0pLbsFVOJDEHxf77QKGcZc3gLUxN2pY24PdPWTwlX7aY4A2vuMYzQqGw+anh0mw==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (54, N'Restaurant 104', N'restaurant54@foodrescue.test', N'AQAAAAIAAYagAAAAEOMIl6bdZidWlyKLlj13H5t+3dEdGnSOpEnk0aIxUZM9IDXHD6lZrmYCyrQa4afNaQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (55, N'Restaurant 106', N'restaurant55@foodrescue.test', N'AQAAAAIAAYagAAAAEL+dMl6AYjbDzwM0+lbiyOurFZ2coYgdCYinxQrswYaf67Hi5s1ggs/PVWszWr1BOQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (56, N'Supermarket 108', N'restaurant56@foodrescue.test', N'AQAAAAIAAYagAAAAECWOYySLiCFWICow8EJ8HS9NVhR1LBs+/niImGFV81aej3Zbe+K5+IWX9SvPAdqZtQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (57, N'Supermarket 109', N'restaurant57@foodrescue.test', N'AQAAAAIAAYagAAAAEFheMPBBDopTeI97FlmteMK9WQPczKuZRx1xuV3J/9qcsKwRSTnNmGun12LaJTs+lw==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (58, N'Restaurant 110', N'restaurant58@foodrescue.test', N'AQAAAAIAAYagAAAAEKp0Jl1uZlhQaqtKKzhyGwUFOw94+jwRLQW1q+Zuxpx5NOAcigt9MZlMH62VWIETpA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (59, N'Bakery 113', N'restaurant59@foodrescue.test', N'AQAAAAIAAYagAAAAEBzGv7Gf61aqSjutpFAvuf2CVXUHiY10FkGwPgFqy+wE6dEWPD2Cvvai11wRHxX4Dw==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (60, N'Restaurant 124', N'restaurant60@foodrescue.test', N'AQAAAAIAAYagAAAAEH6DxMRoRkhW9FTeEbwf7sQ4PVZ4whI5hhwnXVPWw53PZbq6wx2Z72kB5fj+O7TKAA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (61, N'Restaurant 126', N'restaurant61@foodrescue.test', N'AQAAAAIAAYagAAAAEDoJs+xUq41KZI68CnSrAOXYrV81jsxRwJiie/f5XHuliulgOnMcATOdtePCP/tCVw==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (62, N'Restaurant 129', N'restaurant62@foodrescue.test', N'AQAAAAIAAYagAAAAEK+R/93apAJzET6sT1ts/USuIxRxzxMQEtemhBtcu3lhOPVAF1dvmZE0I0yHEr8S2g==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (63, N'Restaurant 132', N'restaurant63@foodrescue.test', N'AQAAAAIAAYagAAAAELAXXJLlW08Re5uq4AOtL1sSRph2G4A0Mzw62r1xDar3wExZ+USyDMZrVV+M93XJtQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (64, N'Restaurant 137', N'restaurant64@foodrescue.test', N'AQAAAAIAAYagAAAAEJdrN7KCtKJqTYiiOBZuSOVk+Zo/eTIsogCb1JTAu7N9yGZHIqjlylxLbo7oUyg9EQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (65, N'Restaurant 139', N'restaurant65@foodrescue.test', N'AQAAAAIAAYagAAAAEF/Q3sv1sSItzof3NgR5YC/yqiq+vFQPTxy8XTVvtau3acU6p9xDW3WV3H24Co+mmQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (66, N'Restaurant 143', N'restaurant66@foodrescue.test', N'AQAAAAIAAYagAAAAEMYC66c/4HDP9nePW5p1GqsNVteE09FNRLE1buBd7eQhtPM22bMFFY9rMsAgU5J6jQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (67, N'Restaurant 145', N'restaurant67@foodrescue.test', N'AQAAAAIAAYagAAAAEG+QwrGdt8Cu6R9ik6lS4jPWeYjUc14gka1YYxDUWJf1ec6dFpz0NO9pL5WJUQMW9g==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (68, N'Restaurant 146', N'restaurant68@foodrescue.test', N'AQAAAAIAAYagAAAAEHVuGhwOej5/kmbxwNZWJRwXXp4r+FEhKMq0H6wrKOVXpWSQcANoXNxBkMq3SNqsoQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (69, N'Bakery 149', N'restaurant69@foodrescue.test', N'AQAAAAIAAYagAAAAEMEj5lgr/6+hqBIA7BCjS+8BTRfcMAE/LYiYTzZOZMxSr1w9hbsSExZtW9k3FhRVgA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (70, N'Restaurant 152', N'restaurant70@foodrescue.test', N'AQAAAAIAAYagAAAAEBOTNuh5UTHE6i6kmXvkQssFT8kbdUb+vfNCeaJeY2IJ3PQO6zA95b6yW8ciCI/WuA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (71, N'Bakery 153', N'restaurant71@foodrescue.test', N'AQAAAAIAAYagAAAAEPsWoAa5xn+YqY72RvAxT88rmriEW20vhTpMCHEHWVtka6Zy/wwxu2pKBiesAhMHdA==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (72, N'Restaurant 157', N'restaurant72@foodrescue.test', N'AQAAAAIAAYagAAAAEOHV+2nNLapNgdutB5pmoqI1Lqong2iiyCQxxNhT3k6qYhXGvYlyL4/2nEMyj+e8/w==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (73, N'Supermarket 161', N'restaurant73@foodrescue.test', N'AQAAAAIAAYagAAAAECMwgGJ8qNFCtA0PIIGHl89APjeFv3IRJJCpyXwI6u8f+IKQgh6+W+s7P2yXmtTqEg==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (74, N'Bakery 162', N'restaurant74@foodrescue.test', N'AQAAAAIAAYagAAAAEFQ1xGiPIlci5heIW+mZuRiHq4AY06N/ZYaBu5tRHFHL8iRdxika3UVWZL/g41r/Pg==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (75, N'Bakery 174', N'restaurant75@foodrescue.test', N'AQAAAAIAAYagAAAAEPKVUcZvcm+ORdN37uBnHgI0g/xcqASCl4CU/YSF2LGSgAsNSt61kIMEpufl2+gdeQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (76, N'Supermarket 177', N'restaurant76@foodrescue.test', N'AQAAAAIAAYagAAAAEGvYRD9q21dsVNNYyybz8Gi7vTk05n82f8ji4D37PkTvoGRGMKJrexI/CRtRmVAFRQ==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (77, N'Restaurant 186', N'restaurant77@foodrescue.test', N'AQAAAAIAAYagAAAAEP9P2MtHt0bn5WOqAfqrsgVtP1Ed7R9zTJFmVmSc2F1EIZfX9ogqAyt6AzkV5+OLZw==', NULL, N'Restaurant', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (78, N'Egyptian Food Bank - Citystars', N'charity1@foodrescue.test', N'AQAAAAIAAYagAAAAEEbyZhYu+3I8zcKXsFVG6W5LmUXbLhffg+0YnsUACHmHN6UC+TmskC0WmptyNNktZg==', NULL, N'Charity', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (79, N'Food Aid Charity 02 - Maadi', N'charity2@foodrescue.test', N'AQAAAAIAAYagAAAAENDZQteeQcWGHeEzBVno6R8olcLYS9/AcJ8vUojYEDs3LLcDjyVU5xpcohdNtY5sNw==', NULL, N'Charity', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (80, N'Food Aid Charity 03 - Heliopolis', N'charity3@foodrescue.test', N'AQAAAAIAAYagAAAAELRbEThiwqUktaXQ9eODrVMVYXcOE/L9tBFA8QmE/J1zk1dCCD+E4q7n47IluazGkQ==', NULL, N'Charity', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (81, N'Egyptian Red Crescent - Beheira Branch', N'charity4@foodrescue.test', N'AQAAAAIAAYagAAAAEDk/oov9SJijyjn1L5FtGsEvrc2qwgaCdrLaZBMJh2iAjzJkLWfruYdacJaaL/+vUg==', NULL, N'Charity', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (82, N'Farha Charity', N'charity5@foodrescue.test', N'AQAAAAIAAYagAAAAEN2YvJix9G7d6HUElT8Qq7PDSqEyUhN6XYpl5oddP2+DsfAE46gubZEq7lcCo21lXQ==', NULL, N'Charity', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (83, N'Resala Charity Association - Shebin El-Kom', N'charity6@foodrescue.test', N'AQAAAAIAAYagAAAAEMQNlSqG3VbPj0AiTpGD/Wrt8YzlXmuGY+FxRmwdYXw5/lXfenUVhAg8SwXGOi6woQ==', NULL, N'Charity', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (84, N'Resala Charity Organization - Mansoura', N'charity7@foodrescue.test', N'AQAAAAIAAYagAAAAENcAWIBWgsVU8ikKLmQkRxr1wSmzi+kidzKTtFvlz1Vm7sQPb751aJCoitMOMgUDeg==', NULL, N'Charity', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (85, N'Egyptian Food Bank - City Centre Alexandria', N'charity8@foodrescue.test', N'AQAAAAIAAYagAAAAEPgRGkgdi0P6ZZyngYScooHKLVWA9lnkluFO9x3gcKTVCvjcqqxTId/Ua2ERTZ6H1g==', NULL, N'Charity', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (86, N'Al Orman Association - Beheira Branch', N'charity9@foodrescue.test', N'AQAAAAIAAYagAAAAEP19GfA7bwhrTjpT8zIewYEHMwBUT7UpflN/1mpAcT2uBkX/S88EqTnL9flhttasOg==', NULL, N'Charity', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (87, N'Egyptian Red Crescent - Suez Branch', N'charity10@foodrescue.test', N'AQAAAAIAAYagAAAAEPcCxX6RzaFC/PH+3qAn31XsfLIjqRfpudF88qJsi5UHiabm5nQMAT3FK6mJ0TcaBg==', NULL, N'Charity', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (88, N'Resala Charity Organization - El Malaha Branch', N'charity11@foodrescue.test', N'AQAAAAIAAYagAAAAEEGsRGPu/lwVAYA6iQWgChPzsoKHg1+AOGxs0RHxT/1X+P9/eoIRTMj2Clp8fw5hLQ==', NULL, N'Charity', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (89, N'Egyptian Red Crescent - Marsa Matruh Branch', N'charity12@foodrescue.test', N'AQAAAAIAAYagAAAAEHe2z1oFmrGv3Mkso76iD09ixBhKGtv9VPmQ8nZjZifTFvots2FL+SNSv8UMaovO1Q==', NULL, N'Charity', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (90, N'Al Orman Association - Tanta', N'charity13@foodrescue.test', N'AQAAAAIAAYagAAAAEIq3wpGmaHWrIAvTkn0g8lByYm6TqihLDNBTYCBEDPkHMLP1fi6EUj4Ohq/g2Rj6mw==', NULL, N'Charity', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (91, N'Misr El Kheir Foundation - Marsa Matruh Branch', N'charity14@foodrescue.test', N'AQAAAAIAAYagAAAAEHXY/dTcrDDWs/PtX7x6vMInztseHVVBC2HGKjYFRAflw15I3pROkMCsdI6AdAP1LA==', NULL, N'Charity', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (92, N'Othman Charitable Establishment', N'charity15@foodrescue.test', N'AQAAAAIAAYagAAAAEO+tZzxpgwynuCQoZKirw7xK/4R6XfTV2dgFu/g8Kbf8DX5yj1AbtCvs7prO6XlMfw==', NULL, N'Charity', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (93, N'Volunteer 01', N'volunteer1@foodrescue.test', N'AQAAAAIAAYagAAAAEO0UCMXUjcS5OwoFlyuTY/+O6LsG7YoUoYrRHpKM2QiF8cV+s90QHi5fkkLJmtW1uw==', NULL, N'Volunteer', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (94, N'Volunteer 02', N'volunteer2@foodrescue.test', N'AQAAAAIAAYagAAAAEAXEb26dCosFhjgtbKRxLhXfgU5NvUp2yypjN37u3Fm2Kpqqct3ZSaDpheNecHcPlA==', NULL, N'Volunteer', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (95, N'Volunteer 03', N'volunteer3@foodrescue.test', N'AQAAAAIAAYagAAAAEE2FgxOe7GrjYX1q9JqhJnoyl71XAgjmi7te8IgSJhmtFmuAq18vAYPxfadGikarOA==', NULL, N'Volunteer', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (96, N'Volunteer 04', N'volunteer4@foodrescue.test', N'AQAAAAIAAYagAAAAEAoRRZ+wMppnSliAXrBfPOKcvDrEIs9yYH1lGdOkL3wW37/9EKGDE9O2JWrp/IBKqA==', NULL, N'Volunteer', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (97, N'Volunteer 05', N'volunteer5@foodrescue.test', N'AQAAAAIAAYagAAAAEMcHx4jmjNkl97ioagMoxBYI+ApBcgdaSVAyKnCDvnTxi9mcJXEv18iBa7LFDyYk4g==', NULL, N'Volunteer', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (98, N'Volunteer 06', N'volunteer6@foodrescue.test', N'AQAAAAIAAYagAAAAEBm2g3syFS2jpETI5CvAVdxuBrUUeIGdzL6UapVsxkJwfhz3/qKUcZjlr7quWp1deQ==', NULL, N'Volunteer', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (99, N'Volunteer 07', N'volunteer7@foodrescue.test', N'AQAAAAIAAYagAAAAEFMcZ35Y+MP6U+xtZGagphk8L/IkWVwaZLb5xIC/MetCMv4FQF/iDZLt4JmqKOx/xA==', NULL, N'Volunteer', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
GO
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (100, N'Volunteer 08', N'volunteer8@foodrescue.test', N'AQAAAAIAAYagAAAAENrw0ZyjNl6MNWdu991dwm4xHcJh35O01FUuByiIvbI7Tnk5sfXL2rK+9J882bQgxQ==', NULL, N'Volunteer', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (101, N'Volunteer 09', N'volunteer9@foodrescue.test', N'AQAAAAIAAYagAAAAEHvDQbJajdeZzPJ82NOqLDaVNdgMQ8T8OzH7hpbU+U793BLWJ4jrF7th0bsDJZp1Jg==', NULL, N'Volunteer', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (102, N'Volunteer 10', N'volunteer10@foodrescue.test', N'AQAAAAIAAYagAAAAEB8q6uCDN1mcckZJ/ZKVISMX4tehzRZ7ADvqeqhCCxqgiIcMStiB2ElZaDYLD89b4w==', NULL, N'Volunteer', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (103, N'Admin', N'admin@foodrescue.test', N'AQAAAAIAAYagAAAAEB3dBa79Z/V79bWGzDJw/csotxudcSdRX2vdH6OepOoAVp6+e1Ly3KZKaJOr+VMlFA==', NULL, N'Admin', CAST(N'2026-11-29T17:58:23.877' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (104, N'Test Charity Tanta', N'charitytanta@foodrescue.test', N'AQAAAAIAAYagAAAAELE9KuScPI9eReJ1OBPLxb9foN1JIcHwnSOz2roEotXr1cuMewassPyFYGDjNmM8HQ==', N'01000000001', N'Charity', CAST(N'2026-11-29T18:21:28.060' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (105, N'Test Restaurant Tanta', N'restauranttanta@foodrescue.test', N'AQAAAAIAAYagAAAAELLiQwCM6ig8O5t0HpZs7qfHndEzdnHoqDcjnI/6enDG/Hmzwqt2pwZB6PtrtAJsDQ==', N'01000000002', N'Restaurant', CAST(N'2026-11-29T18:24:40.717' AS DateTime))
INSERT [dbo].[Users] ([Id], [Name], [Email], [PasswordHash], [Phone], [Role], [CreatedAt]) VALUES (106, N'Test Volunteer', N'testvolunteer@foodrescue.test', N'AQAAAAIAAYagAAAAEELQDSu+jJRpXiU0G3JeDNMPHMAkemYcFmhRxFJ/6e7qzUe/ETsvQw79DeEelmFU5w==', N'01000000003', N'Volunteer', CAST(N'2026-11-29T18:25:34.690' AS DateTime))
SET IDENTITY_INSERT [dbo].[Users] OFF
GO
SET IDENTITY_INSERT [dbo].[Volunteers] ON 

INSERT [dbo].[Volunteers] ([Id], [UserId], [City], [VehicleType], [IsAvailable]) VALUES (1, 93, N'Cairo', N'Motorcycle', 1)
INSERT [dbo].[Volunteers] ([Id], [UserId], [City], [VehicleType], [IsAvailable]) VALUES (2, 94, N'Cairo', N'Car', 1)
INSERT [dbo].[Volunteers] ([Id], [UserId], [City], [VehicleType], [IsAvailable]) VALUES (3, 95, N'Giza', N'Car', 1)
INSERT [dbo].[Volunteers] ([Id], [UserId], [City], [VehicleType], [IsAvailable]) VALUES (4, 96, N'Alexandria', N'Motorcycle', 1)
INSERT [dbo].[Volunteers] ([Id], [UserId], [City], [VehicleType], [IsAvailable]) VALUES (5, 97, N'Alexandria', N'Car', 1)
INSERT [dbo].[Volunteers] ([Id], [UserId], [City], [VehicleType], [IsAvailable]) VALUES (6, 98, N'Tanta', N'Motorcycle', 1)
INSERT [dbo].[Volunteers] ([Id], [UserId], [City], [VehicleType], [IsAvailable]) VALUES (7, 99, N'Tanta', N'Car', 1)
INSERT [dbo].[Volunteers] ([Id], [UserId], [City], [VehicleType], [IsAvailable]) VALUES (8, 100, N'Mansoura', N'Motorcycle', 1)
INSERT [dbo].[Volunteers] ([Id], [UserId], [City], [VehicleType], [IsAvailable]) VALUES (9, 101, N'Aswan', N'Car', 1)
INSERT [dbo].[Volunteers] ([Id], [UserId], [City], [VehicleType], [IsAvailable]) VALUES (10, 102, N'Cairo', N'Bicycle', 1)
INSERT [dbo].[Volunteers] ([Id], [UserId], [City], [VehicleType], [IsAvailable]) VALUES (11, 106, N'Tanta', NULL, 1)
SET IDENTITY_INSERT [dbo].[Volunteers] OFF
GO
/****** Object:  Index [UQ_Charities_UserId]    Script Date: 11/29/2026 8:32:23 PM ******/
ALTER TABLE [dbo].[Charities] ADD  CONSTRAINT [UQ_Charities_UserId] UNIQUE NONCLUSTERED 
(
	[UserId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UQ_Deliveries_DonationRequestId]    Script Date: 11/29/2026 8:32:23 PM ******/
ALTER TABLE [dbo].[Deliveries] ADD  CONSTRAINT [UQ_Deliveries_DonationRequestId] UNIQUE NONCLUSTERED 
(
	[DonationRequestId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Deliveries_VolunteerId]    Script Date: 11/29/2026 8:32:23 PM ******/
CREATE NONCLUSTERED INDEX [IX_Deliveries_VolunteerId] ON [dbo].[Deliveries]
(
	[VolunteerId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_DonationRequests_CharityId]    Script Date: 11/29/2026 8:32:23 PM ******/
CREATE NONCLUSTERED INDEX [IX_DonationRequests_CharityId] ON [dbo].[DonationRequests]
(
	[CharityId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_DonationRequests_DonationId]    Script Date: 11/29/2026 8:32:23 PM ******/
CREATE NONCLUSTERED INDEX [IX_DonationRequests_DonationId] ON [dbo].[DonationRequests]
(
	[DonationId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UX_DonationRequests_Donation_Charity]    Script Date: 11/29/2026 8:32:23 PM ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_DonationRequests_Donation_Charity] ON [dbo].[DonationRequests]
(
	[DonationId] ASC,
	[CharityId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UX_DonationRequests_OneAccepted]    Script Date: 11/29/2026 8:32:23 PM ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_DonationRequests_OneAccepted] ON [dbo].[DonationRequests]
(
	[DonationId] ASC
)
WHERE ([Status]='Accepted')
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Donations_RestaurantId]    Script Date: 11/29/2026 8:32:23 PM ******/
CREATE NONCLUSTERED INDEX [IX_Donations_RestaurantId] ON [dbo].[Donations]
(
	[RestaurantId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Donations_Status]    Script Date: 11/29/2026 8:32:23 PM ******/
CREATE NONCLUSTERED INDEX [IX_Donations_Status] ON [dbo].[Donations]
(
	[Status] ASC,
	[ExpiryTime] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Notifications_UserId]    Script Date: 11/29/2026 8:32:23 PM ******/
CREATE NONCLUSTERED INDEX [IX_Notifications_UserId] ON [dbo].[Notifications]
(
	[UserId] ASC,
	[IsRead] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Predictions_RestaurantId]    Script Date: 11/29/2026 8:32:23 PM ******/
CREATE NONCLUSTERED INDEX [IX_Predictions_RestaurantId] ON [dbo].[Predictions]
(
	[RestaurantId] ASC,
	[PredictionDate] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Restaurants_City]    Script Date: 11/29/2026 8:32:23 PM ******/
CREATE NONCLUSTERED INDEX [IX_Restaurants_City] ON [dbo].[Restaurants]
(
	[City] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UX_Restaurants_CenterId]    Script Date: 11/29/2026 8:32:23 PM ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_Restaurants_CenterId] ON [dbo].[Restaurants]
(
	[CenterId] ASC
)
WHERE ([CenterId] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UX_Restaurants_UserId]    Script Date: 11/29/2026 8:32:23 PM ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_Restaurants_UserId] ON [dbo].[Restaurants]
(
	[UserId] ASC
)
WHERE ([UserId] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_Users_Email]    Script Date: 11/29/2026 8:32:23 PM ******/
ALTER TABLE [dbo].[Users] ADD  CONSTRAINT [UQ_Users_Email] UNIQUE NONCLUSTERED 
(
	[Email] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UQ_Volunteers_UserId]    Script Date: 11/29/2026 8:32:23 PM ******/
ALTER TABLE [dbo].[Volunteers] ADD  CONSTRAINT [UQ_Volunteers_UserId] UNIQUE NONCLUSTERED 
(
	[UserId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Charities] ADD  CONSTRAINT [DF_Charities_Capacity]  DEFAULT ((0)) FOR [Capacity]
GO
ALTER TABLE [dbo].[Charities] ADD  CONSTRAINT [DF_Charities_Demand]  DEFAULT ((0)) FOR [CurrentDemand]
GO
ALTER TABLE [dbo].[Deliveries] ADD  CONSTRAINT [DF_Deliveries_Status]  DEFAULT ('Assigned') FOR [Status]
GO
ALTER TABLE [dbo].[DonationRequests] ADD  CONSTRAINT [DF_DonationRequests_Status]  DEFAULT ('Pending') FOR [Status]
GO
ALTER TABLE [dbo].[DonationRequests] ADD  CONSTRAINT [DF_DonationRequests_RequestedAt]  DEFAULT (getdate()) FOR [RequestedAt]
GO
ALTER TABLE [dbo].[Donations] ADD  CONSTRAINT [DF_Donations_Status]  DEFAULT ('Available') FOR [Status]
GO
ALTER TABLE [dbo].[Donations] ADD  CONSTRAINT [DF_Donations_CreatedAt]  DEFAULT (getdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[Notifications] ADD  CONSTRAINT [DF_Notifications_IsRead]  DEFAULT ((0)) FOR [IsRead]
GO
ALTER TABLE [dbo].[Notifications] ADD  CONSTRAINT [DF_Notifications_CreatedAt]  DEFAULT (getdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[Predictions] ADD  CONSTRAINT [DF_Predictions_CreatedAt]  DEFAULT (getdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[Users] ADD  CONSTRAINT [DF_Users_CreatedAt]  DEFAULT (getdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[Volunteers] ADD  CONSTRAINT [DF_Volunteers_IsAvailable]  DEFAULT ((1)) FOR [IsAvailable]
GO
ALTER TABLE [dbo].[Charities]  WITH CHECK ADD  CONSTRAINT [FK_Charities_Users] FOREIGN KEY([UserId])
REFERENCES [dbo].[Users] ([Id])
GO
ALTER TABLE [dbo].[Charities] CHECK CONSTRAINT [FK_Charities_Users]
GO
ALTER TABLE [dbo].[Deliveries]  WITH CHECK ADD  CONSTRAINT [FK_Deliveries_DonationRequests] FOREIGN KEY([DonationRequestId])
REFERENCES [dbo].[DonationRequests] ([Id])
GO
ALTER TABLE [dbo].[Deliveries] CHECK CONSTRAINT [FK_Deliveries_DonationRequests]
GO
ALTER TABLE [dbo].[Deliveries]  WITH CHECK ADD  CONSTRAINT [FK_Deliveries_Volunteers] FOREIGN KEY([VolunteerId])
REFERENCES [dbo].[Volunteers] ([Id])
GO
ALTER TABLE [dbo].[Deliveries] CHECK CONSTRAINT [FK_Deliveries_Volunteers]
GO
ALTER TABLE [dbo].[DonationRequests]  WITH CHECK ADD  CONSTRAINT [FK_DonationRequests_Charities] FOREIGN KEY([CharityId])
REFERENCES [dbo].[Charities] ([Id])
GO
ALTER TABLE [dbo].[DonationRequests] CHECK CONSTRAINT [FK_DonationRequests_Charities]
GO
ALTER TABLE [dbo].[DonationRequests]  WITH CHECK ADD  CONSTRAINT [FK_DonationRequests_Donations] FOREIGN KEY([DonationId])
REFERENCES [dbo].[Donations] ([Id])
GO
ALTER TABLE [dbo].[DonationRequests] CHECK CONSTRAINT [FK_DonationRequests_Donations]
GO
ALTER TABLE [dbo].[Donations]  WITH CHECK ADD  CONSTRAINT [FK_Donations_Restaurants] FOREIGN KEY([RestaurantId])
REFERENCES [dbo].[Restaurants] ([Id])
GO
ALTER TABLE [dbo].[Donations] CHECK CONSTRAINT [FK_Donations_Restaurants]
GO
ALTER TABLE [dbo].[Notifications]  WITH CHECK ADD  CONSTRAINT [FK_Notifications_Users] FOREIGN KEY([UserId])
REFERENCES [dbo].[Users] ([Id])
GO
ALTER TABLE [dbo].[Notifications] CHECK CONSTRAINT [FK_Notifications_Users]
GO
ALTER TABLE [dbo].[Predictions]  WITH CHECK ADD  CONSTRAINT [FK_Predictions_Restaurants] FOREIGN KEY([RestaurantId])
REFERENCES [dbo].[Restaurants] ([Id])
GO
ALTER TABLE [dbo].[Predictions] CHECK CONSTRAINT [FK_Predictions_Restaurants]
GO
ALTER TABLE [dbo].[Restaurants]  WITH CHECK ADD  CONSTRAINT [FK_Restaurants_Users] FOREIGN KEY([UserId])
REFERENCES [dbo].[Users] ([Id])
GO
ALTER TABLE [dbo].[Restaurants] CHECK CONSTRAINT [FK_Restaurants_Users]
GO
ALTER TABLE [dbo].[Volunteers]  WITH CHECK ADD  CONSTRAINT [FK_Volunteers_Users] FOREIGN KEY([UserId])
REFERENCES [dbo].[Users] ([Id])
GO
ALTER TABLE [dbo].[Volunteers] CHECK CONSTRAINT [FK_Volunteers_Users]
GO
ALTER TABLE [dbo].[Charities]  WITH CHECK ADD  CONSTRAINT [CK_Charities_Capacity] CHECK  (([Capacity]>=(0) AND [CurrentDemand]>=(0)))
GO
ALTER TABLE [dbo].[Charities] CHECK CONSTRAINT [CK_Charities_Capacity]
GO
ALTER TABLE [dbo].[Deliveries]  WITH CHECK ADD  CONSTRAINT [CK_Deliveries_Status] CHECK  (([Status]='Cancelled' OR [Status]='Delivered' OR [Status]='Picked Up' OR [Status]='Assigned'))
GO
ALTER TABLE [dbo].[Deliveries] CHECK CONSTRAINT [CK_Deliveries_Status]
GO
ALTER TABLE [dbo].[DonationRequests]  WITH CHECK ADD  CONSTRAINT [CK_DonationRequests_Status] CHECK  (([Status]='Cancelled' OR [Status]='Rejected' OR [Status]='Accepted' OR [Status]='Pending'))
GO
ALTER TABLE [dbo].[DonationRequests] CHECK CONSTRAINT [CK_DonationRequests_Status]
GO
ALTER TABLE [dbo].[Donations]  WITH CHECK ADD  CONSTRAINT [CK_Donations_Quantity] CHECK  (([Quantity]>(0) AND [ShelfLifeHours]>(0)))
GO
ALTER TABLE [dbo].[Donations] CHECK CONSTRAINT [CK_Donations_Quantity]
GO
ALTER TABLE [dbo].[Donations]  WITH CHECK ADD  CONSTRAINT [CK_Donations_Status] CHECK  (([Status]='Expired' OR [Status]='Cancelled' OR [Status]='Delivered' OR [Status]='Picked Up' OR [Status]='Accepted' OR [Status]='Requested' OR [Status]='Available'))
GO
ALTER TABLE [dbo].[Donations] CHECK CONSTRAINT [CK_Donations_Status]
GO
ALTER TABLE [dbo].[Restaurants]  WITH CHECK ADD  CONSTRAINT [CK_Restaurants_SourceType] CHECK  (([SourceType]='Supermarket' OR [SourceType]='Bakery' OR [SourceType]='Restaurant'))
GO
ALTER TABLE [dbo].[Restaurants] CHECK CONSTRAINT [CK_Restaurants_SourceType]
GO
ALTER TABLE [dbo].[Users]  WITH CHECK ADD  CONSTRAINT [CK_Users_Role] CHECK  (([Role]='Volunteer' OR [Role]='Charity' OR [Role]='Restaurant' OR [Role]='Admin'))
GO
ALTER TABLE [dbo].[Users] CHECK CONSTRAINT [CK_Users_Role]
GO

SELECT 'Users' AS TableName, COUNT(*) AS Total FROM dbo.Users
UNION ALL SELECT 'Restaurants', COUNT(*) FROM dbo.Restaurants
UNION ALL SELECT 'Charities', COUNT(*) FROM dbo.Charities
UNION ALL SELECT 'Volunteers', COUNT(*) FROM dbo.Volunteers
UNION ALL SELECT 'Donations', COUNT(*) FROM dbo.Donations
UNION ALL SELECT 'DonationRequests', COUNT(*) FROM dbo.DonationRequests
UNION ALL SELECT 'Deliveries', COUNT(*) FROM dbo.Deliveries
UNION ALL SELECT 'Notifications', COUNT(*) FROM dbo.Notifications
UNION ALL SELECT 'Predictions', COUNT(*) FROM dbo.Predictions;
GO
