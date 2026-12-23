# RetailLab data dictionary

All amounts are synthetic USD. Calendar dates follow the Gregorian calendar. SoldAt is a synthetic local wall-clock value with no time-zone offset. The uniform 6% sales tax is a teaching simplification.

| Table | Grain and key | Main fields and relationships |
|---|---|---|
| dbo.Location | One store or fulfillment warehouse, Id | City, StateCode, Kind (S store, W warehouse) |
| dbo.Category | One product category, Id | Name |
| dbo.Brand | One fictional brand, Id | Name |
| dbo.Supplier | One fictional supplier, Id | Name |
| dbo.Employee | One store employee, Id | Name, LocationId |
| dbo.Customer | One customer account, Id | Name, optional synthetic Email, StateCode, creation/change dates |
| dbo.Product | One catalog SKU, Id | BrandId, CategoryId, BaseCost, availability, optional discontinuation and last-change dates |
| sales.Price | One effective price per product/date, ProductId + EffectiveOn | UnitPrice |
| purchasing.Receipt | One purchase receipt, Id | ReceivedOn, LocationId, SupplierId, Total |
| purchasing.ReceiptLine | One SKU on a receipt, Id | ReceiptId, ProductId, Quantity, actual UnitCost |
| sales.Sale | One order, Id | SoldAt, RecordedOn, ChangedOn, CustomerId, LocationId, EmployeeId for store sales, Channel (S store, O online), Subtotal, Discount, Tax, optional Note |
| sales.SaleLine | One SKU on an order, Id | SaleId, ProductId, Quantity, historical UnitPrice, standard UnitCost, DiscountRate and Discount |
| sales.Payment | One captured payment per order, SaleId | PaidOn, Method, Amount including tax |
| sales.SaleReturn | One return event per order, Id | SaleId, ReturnedOn, Refund including tax |
| sales.ReturnLine | One SKU returned from an order line, Id | ReturnId, SaleLineId, Quantity, Refund |
| inventory.Movement | One source line stock event, Id | ProductId, LocationId, RecordedOn, signed Quantity, exactly one receipt/sale/return line reference |
| dbo.OperatingExpense | One expense by location/date/kind, Id | LocationId, IncurredOn, Kind, Amount |
| dbo.DatasetRelease | One successful local installation, ReleaseId | BaseReleaseId, Cutoff, InstalledUtc |

Discount is rounded to cents at line level. Sale tax is rounded at order level. Return tax is calculated on the eligible refunded line net. Stock is received into the selling location and eligible returns restore stock. The ledger ordered by Id reflects booking order. RecordedOn tracks booking, while SoldAt tracks sale time.

Customer, Product, Employee, Sale and SaleLine expose Version columns of type rowversion. Rowversion is a database-scoped change counter. Import assigns new values and copies business keys. Incremental readers can persist a local watermark to find inserted or updated rows. Deleted rows require a separate deletion mechanism or reconciliation.
