CREATE SCHEMA sales;
GO
CREATE SCHEMA purchasing;
GO
CREATE SCHEMA inventory;
GO
CREATE TABLE dbo.Location(
 Id int IDENTITY PRIMARY KEY,
 Name nvarchar(80) NOT NULL UNIQUE,
 City nvarchar(50) NOT NULL,
 StateCode char(2) NOT NULL,
 Kind char(1) NOT NULL CHECK(Kind IN ('S','W'))
);
CREATE TABLE dbo.Category(Id int IDENTITY PRIMARY KEY, Name nvarchar(60) NOT NULL UNIQUE);
CREATE TABLE dbo.Brand(Id int IDENTITY PRIMARY KEY, Name nvarchar(60) NOT NULL UNIQUE);
CREATE TABLE dbo.Supplier(Id int IDENTITY PRIMARY KEY, Name nvarchar(80) NOT NULL UNIQUE);
CREATE TABLE dbo.Employee(
 Id int IDENTITY PRIMARY KEY,
 Name nvarchar(80) NOT NULL,
 LocationId int NOT NULL REFERENCES dbo.Location,
 Version rowversion
);
CREATE TABLE dbo.Customer(
 Id int IDENTITY PRIMARY KEY,
 Name nvarchar(80) NOT NULL,
 Email nvarchar(100) NULL,
 StateCode char(2) NOT NULL,
 CreatedOn date NOT NULL,
 ChangedOn date NOT NULL,
 Version rowversion,
 CHECK(ChangedOn>=CreatedOn)
);
CREATE TABLE dbo.Product(
 Id int IDENTITY PRIMARY KEY,
 Sku varchar(24) NOT NULL UNIQUE,
 Name nvarchar(100) NOT NULL,
 CategoryId int NOT NULL REFERENCES dbo.Category,
 BrandId int NOT NULL REFERENCES dbo.Brand,
 BaseCost decimal(12,2) NOT NULL CHECK(BaseCost>0),
 AvailableOn date NOT NULL,
 DiscontinuedOn date NULL,
 ChangedOn date NOT NULL,
 Version rowversion,
 CHECK(ChangedOn>=AvailableOn AND (DiscontinuedOn IS NULL OR DiscontinuedOn>=AvailableOn))
);
CREATE TABLE sales.Price(
 ProductId int NOT NULL REFERENCES dbo.Product,
 EffectiveOn date NOT NULL,
 UnitPrice decimal(12,2) NOT NULL CHECK(UnitPrice>0),
 PRIMARY KEY(ProductId,EffectiveOn)
);
CREATE TABLE purchasing.Receipt(
 Id bigint IDENTITY PRIMARY KEY,
 ReceivedOn date NOT NULL,
 LocationId int NOT NULL REFERENCES dbo.Location,
 SupplierId int NOT NULL REFERENCES dbo.Supplier,
 Total decimal(14,2) NOT NULL CHECK(Total>0)
);
CREATE TABLE purchasing.ReceiptLine(
 Id bigint IDENTITY PRIMARY KEY,
 ReceiptId bigint NOT NULL REFERENCES purchasing.Receipt,
 ProductId int NOT NULL REFERENCES dbo.Product,
 Quantity smallint NOT NULL CHECK(Quantity>0),
 UnitCost decimal(12,2) NOT NULL CHECK(UnitCost>0),
 UNIQUE(ReceiptId,ProductId)
);
CREATE TABLE sales.Sale(
 Id bigint IDENTITY PRIMARY KEY,
 SoldAt datetime2(0) NOT NULL,
 RecordedOn date NOT NULL,
 ChangedOn date NOT NULL,
 LocationId int NOT NULL REFERENCES dbo.Location,
 CustomerId int NOT NULL REFERENCES dbo.Customer,
 EmployeeId int NULL REFERENCES dbo.Employee,
 Channel char(1) NOT NULL CHECK(Channel IN ('S','O')),
 Subtotal decimal(14,2) NOT NULL CHECK(Subtotal>0),
 Discount decimal(14,2) NOT NULL,
 Tax decimal(14,2) NOT NULL CHECK(Tax>=0),
 Note nvarchar(60) NULL,
 Version rowversion,
 CHECK(Discount BETWEEN 0 AND Subtotal),
 CHECK(RecordedOn>=CONVERT(date,SoldAt) AND ChangedOn>=RecordedOn),
 CHECK((Channel='S' AND EmployeeId IS NOT NULL) OR (Channel='O' AND EmployeeId IS NULL))
);
CREATE TABLE sales.SaleLine(
 Id bigint IDENTITY PRIMARY KEY,
 SaleId bigint NOT NULL REFERENCES sales.Sale,
 ProductId int NOT NULL REFERENCES dbo.Product,
 Quantity smallint NOT NULL CHECK(Quantity>0),
 UnitPrice decimal(12,2) NOT NULL CHECK(UnitPrice>0),
 UnitCost decimal(12,2) NOT NULL CHECK(UnitCost>0),
 DiscountRate decimal(5,4) NOT NULL CHECK(DiscountRate BETWEEN 0 AND 1),
 Discount decimal(12,2) NOT NULL CHECK(Discount>=0),
 Version rowversion,
 UNIQUE(SaleId,ProductId)
);
CREATE TABLE sales.Payment(
 SaleId bigint PRIMARY KEY REFERENCES sales.Sale,
 PaidOn date NOT NULL,
 Method varchar(12) NOT NULL CHECK(Method IN ('Card','Cash','Wallet')),
 Amount decimal(14,2) NOT NULL CHECK(Amount>=0)
);
CREATE TABLE sales.SaleReturn(
 Id bigint IDENTITY PRIMARY KEY,
 SaleId bigint NOT NULL UNIQUE REFERENCES sales.Sale,
 ReturnedOn date NOT NULL,
 Refund decimal(14,2) NOT NULL CHECK(Refund>=0)
);
CREATE TABLE sales.ReturnLine(
 Id bigint IDENTITY PRIMARY KEY,
 ReturnId bigint NOT NULL REFERENCES sales.SaleReturn,
 SaleLineId bigint NOT NULL UNIQUE REFERENCES sales.SaleLine,
 Quantity smallint NOT NULL CHECK(Quantity>0),
 Refund decimal(14,2) NOT NULL CHECK(Refund>=0)
);
CREATE TABLE inventory.Movement(
 Id bigint IDENTITY PRIMARY KEY,
 RecordedOn date NOT NULL,
 LocationId int NOT NULL REFERENCES dbo.Location,
 ProductId int NOT NULL REFERENCES dbo.Product,
 Quantity smallint NOT NULL CHECK(Quantity<>0),
 ReceiptLineId bigint NULL REFERENCES purchasing.ReceiptLine,
 SaleLineId bigint NULL REFERENCES sales.SaleLine,
 ReturnLineId bigint NULL REFERENCES sales.ReturnLine,
 CHECK((CASE WHEN ReceiptLineId IS NULL THEN 0 ELSE 1 END +
        CASE WHEN SaleLineId IS NULL THEN 0 ELSE 1 END +
        CASE WHEN ReturnLineId IS NULL THEN 0 ELSE 1 END)=1),
 CHECK((Quantity<0 AND SaleLineId IS NOT NULL) OR (Quantity>0 AND SaleLineId IS NULL))
);
CREATE UNIQUE INDEX UX_Movement_Receipt ON inventory.Movement(ReceiptLineId) WHERE ReceiptLineId IS NOT NULL;
CREATE UNIQUE INDEX UX_Movement_Sale ON inventory.Movement(SaleLineId) WHERE SaleLineId IS NOT NULL;
CREATE UNIQUE INDEX UX_Movement_Return ON inventory.Movement(ReturnLineId) WHERE ReturnLineId IS NOT NULL;
CREATE INDEX IX_Movement_Stock ON inventory.Movement(LocationId,ProductId,Id) INCLUDE(Quantity);
CREATE INDEX IX_Sale_Recorded ON sales.Sale(RecordedOn,Id);
CREATE INDEX IX_Sale_Customer ON sales.Sale(CustomerId,SoldAt);
CREATE INDEX IX_Receipt_Date ON purchasing.Receipt(ReceivedOn,Id);
CREATE INDEX IX_Return_Date ON sales.SaleReturn(ReturnedOn,Id);
CREATE TABLE dbo.OperatingExpense(
 Id bigint IDENTITY PRIMARY KEY,
 LocationId int NOT NULL REFERENCES dbo.Location,
 IncurredOn date NOT NULL,
 Kind varchar(16) NOT NULL CHECK(Kind IN ('Rent','Utilities','Marketing')),
 Amount decimal(14,2) NOT NULL CHECK(Amount>0),
 UNIQUE(LocationId,IncurredOn,Kind)
);
CREATE TABLE dbo.DatasetRelease(
 ReleaseId varchar(50) NOT NULL PRIMARY KEY,
 BaseReleaseId varchar(50) NULL REFERENCES dbo.DatasetRelease,
 Cutoff date NOT NULL UNIQUE,
 InstalledUtc datetime2(0) NOT NULL DEFAULT SYSUTCDATETIME()
);
