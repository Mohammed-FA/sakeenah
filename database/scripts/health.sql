-- Read-only overview for support: version, installations, queue, recent failures.
SELECT MAX(Id) AS ContentVersion, MAX(CreatedAtUtc) AS LastContentChangeUtc FROM ContentVersions;
SELECT Platform, COUNT(*) AS Installations, MAX(LastSyncAtUtc) AS LastSyncUtc FROM DeviceInstallations GROUP BY Platform;
SELECT Status, COUNT(*) AS Items, MIN(NextAttemptAtUtc) AS OldestDueUtc FROM NotificationQueue GROUP BY Status;
SELECT TOP (10) TitleAr, Attempts, LastError, ScheduledAtUtc FROM NotificationQueue WHERE LastError IS NOT NULL ORDER BY ScheduledAtUtc DESC;
SELECT t.name AS TableName, SUM(p.rows) AS [Rows] FROM sys.tables t JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1) GROUP BY t.name ORDER BY [Rows] DESC;
