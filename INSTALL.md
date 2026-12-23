# Install RetailLab

Use SQL Server 2025 and sqlcmd with Windows integrated authentication. Run SQL only from packages you trust. Extract the complete ZIP into an empty directory and run from that directory. Check the release asset digest on GitHub and the individual file digests in manifest.json.

```powershell
sqlcmd -S '(localdb)\MSSQLLocalDB' -E -b -f 65001 -i install.sql -v TargetDatabase=RetailLab
```

Set the server to your SQL Server 2025 instance as needed. Use a simple database identifier with letters, digits and underscores. The full installer creates a fresh database and refuses an existing name. If a full import is interrupted, the absence of a dbo.DatasetRelease row means it is incomplete. Use a fresh name for a retry, or remove the incomplete database yourself after verifying its identity and authorization.

Run the same command from the incremental package directory to update a compatible installation. The SQL script checks the latest installed release ID and applies the change and its release marker in one transaction. Allow sufficient transaction log space. An incremental package with an older or already applied base stops. Start with a current full package if your installed version cannot be upgraded by the available increment.

Business identifiers survive import. SQL Server generates rowversion values in each installed database.
