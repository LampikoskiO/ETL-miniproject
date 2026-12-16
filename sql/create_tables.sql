
IF OBJECT_ID(N'dbo.DimDate', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[DimDate]
(
[year_quarter] nvarchar(50) NOT NULL ,
[year]             smallint NOT NULL ,
[quarter]          tinyint NOT NULL ,
CONSTRAINT [PK_DimDate] PRIMARY KEY CLUSTERED ([year_quarter] ASC)
);
END;


IF OBJECT_ID(N'dbo.FactUnemployment', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[FactUnemployment]

(
[country]           nvarchar(20) NOT NULL ,
[year_quarter]      nvarchar(50) NOT NULL ,
[gender]            nvarchar(10) NOT NULL ,
[age_group]         nvarchar(10) NOT NULL ,
[unemployment_rate] float NOT NULL ,
CONSTRAINT [PK_FactUnemployment] PRIMARY KEY CLUSTERED ([country] ASC, [year_quarter] ASC, [gender] ASC, [age_group] ASC),
CONSTRAINT [FK_FactUnemployment_DimDate] FOREIGN KEY ([year_quarter])  REFERENCES [dbo].[DimDate]([year_quarter])
);
END;


 
IF OBJECT_ID(N'dbo.FactMacroeconomics', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[FactMacroeconomics]
(
[country]          nvarchar(20) NOT NULL ,
[year_quarter_key] nvarchar(50) NOT NULL ,
[gdp]              float NOT NULL ,
[inflation]        float NOT NULL ,
CONSTRAINT [PK_FactMacroeconomics] PRIMARY KEY CLUSTERED ([country] ASC, [year_quarter_key] ASC),
CONSTRAINT [FK_FactMacroeconomics_DimDate] FOREIGN KEY ([year_quarter_key])  REFERENCES [dbo].[DimDate]([year_quarter])
);
END;


IF OBJECT_ID(N'dbo.FactEducation', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[FactEducation]
(
[country]         nvarchar(20) NOT NULL ,
[year]            smallint NOT NULL ,
[gender]          nvarchar(10) NOT NULL ,
[age_group]       nvarchar(10) NOT NULL ,
[bachelor_degree] int NOT NULL ,
[master_degree]   int NOT NULL ,
CONSTRAINT [PK_FactEducation] PRIMARY KEY CLUSTERED ([country] ASC, [year] ASC, [gender] ASC, [age_group] ASC)
);
END;