EXEC tSQLt.NewTestClass 'ResultSetCaptureTests';
GO
CREATE PROC ResultSetCaptureTests.[test ResultSetCapture returns specified result set]
AS
BEGIN
    CREATE TABLE #Actual (val INT);
    
    EXEC tSQLt.ResultSetCapture 'null, null, #Actual', 'SELECT 1 AS val; SELECT 2 AS val; SELECT 3 AS val UNION ALL SELECT 4 UNION ALL SELECT 5;';
    
    CREATE TABLE #Expected (val INT);
    INSERT INTO #Expected
    SELECT 3 AS val UNION ALL SELECT 4 UNION ALL SELECT 5;
    
    EXEC tSQLt.AssertEqualsTable '#Actual', '#Expected';
END;
GO

CREATE PROC ResultSetCaptureTests.[test ResultSetCapture returns specified result set with multiple columns]
AS
BEGIN
    CREATE TABLE #Actual (val1 INT, val2 VARCHAR(3));
    
    EXEC tSQLt.ResultSetCapture 'null, #Actual', 'SELECT 1 AS val; SELECT 3 AS val1, ''ABC'' AS val2 UNION ALL SELECT 4, ''DEF'' UNION ALL SELECT 5, ''GHI''; SELECT 2 AS val;';
    
    CREATE TABLE #Expected (val1 INT, val2 VARCHAR(3));
    INSERT INTO #Expected
    SELECT 3 AS val1, 'ABC' AS val2 UNION ALL SELECT 4, 'DEF' UNION ALL SELECT 5, 'GHI';
    
    EXEC tSQLt.AssertEqualsTable '#Actual', '#Expected';
END;
GO

CREATE PROC ResultSetCaptureTests.[test ResultSetCapture returns multiple result sets]
AS
BEGIN
    CREATE TABLE #Actual1 (val INT);
    CREATE TABLE #Actual2 (val INT);
    CREATE TABLE #Actual3 (val INT);
    
    EXEC tSQLt.ResultSetCapture '#Actual1, #Actual2, #Actual3', 'SELECT 1 AS val; SELECT 2 AS val; SELECT 3 AS val UNION ALL SELECT 4 UNION ALL SELECT 5;';
    
    CREATE TABLE #Expected1 (val INT);
    INSERT INTO #Expected1
    SELECT 1 AS val;

    CREATE TABLE #Expected2 (val INT);
    INSERT INTO #Expected2
    SELECT 2 AS val;

    CREATE TABLE #Expected3 (val INT);
    INSERT INTO #Expected3
    SELECT 3 AS val UNION ALL SELECT 4 UNION ALL SELECT 5;


    EXEC tSQLt.AssertEqualsTable '#Actual1', '#Expected1';
    EXEC tSQLt.AssertEqualsTable '#Actual2', '#Expected2';
    EXEC tSQLt.AssertEqualsTable '#Actual3', '#Expected3';  
END;
GO

CREATE PROC ResultSetCaptureTests.[test ResultSetCapture throws error if supplied table not recognized]
AS
BEGIN
    DECLARE @err NVARCHAR(MAX); SET @err = '--NO Error Thrown!--';

    CREATE TABLE #Actual (val INT);

    BEGIN TRY
        EXEC tSQLt.ResultSetCapture 'ThisTableDoesNotExist', 'SELECT 1 AS val; SELECT 2 AS val; SELECT 3 AS val;';
    END TRY
    BEGIN CATCH
        SET @err = ERROR_MESSAGE();
    END CATCH
    
    IF @err NOT LIKE '%A .NET Framework error occurred during execution of user-defined routine or aggregate "ResultSetCapture"%'
    BEGIN
        EXEC tSQLt.Fail 'Unexpected error message was: ', @err;
    END;
END;
GO

CREATE PROC ResultSetCaptureTests.[test ResultSetCapture throws error if supplied table names are not strings]
AS
BEGIN
    DECLARE @err NVARCHAR(MAX); SET @err = '--NO Error Thrown!--';

    CREATE TABLE #Actual (val INT);

    BEGIN TRY
        EXEC tSQLt.ResultSetCapture '1', 'SELECT 1 AS val; SELECT 2 AS val; SELECT 3 AS val;';
    END TRY
    BEGIN CATCH
        SET @err = ERROR_MESSAGE();
    END CATCH
    
    IF @err NOT LIKE '%A .NET Framework error occurred during execution of user-defined routine or aggregate "ResultSetCapture"%'
    BEGIN
        EXEC tSQLt.Fail 'Unexpected error message was: ', @err;
    END;
END;
GO

CREATE PROC ResultSetCaptureTests.[test ResultSetCapture throws error if one more table name is supplied than results sets returned]
AS
BEGIN
    DECLARE @err NVARCHAR(MAX); SET @err = '--NO Error Thrown!--';

    CREATE TABLE #Actual (val INT);

    BEGIN TRY
        EXEC tSQLt.ResultSetCapture 'null, null, null, null', 'SELECT 1 AS val; SELECT 2 AS val; SELECT 3 AS val;';
    END TRY
    BEGIN CATCH
        SET @err = ERROR_MESSAGE();
    END CATCH
    
    IF @err NOT LIKE '%Execution returned only 3 ResultSets. 4 tables supplied.%'
    BEGIN
        EXEC tSQLt.Fail 'Unexpected error message was: ', @err;
    END;
END;
GO

CREATE PROC ResultSetCaptureTests.[test ResultSetCapture throws error if more table names are supplied than result sets returned]
AS
BEGIN
    DECLARE @err NVARCHAR(MAX); SET @err = '--NO Error Thrown!--';

    CREATE TABLE #Actual (val INT);

    BEGIN TRY
        EXEC tSQLt.ResultSetCapture 'null, null, null, null, null, A, B, C', 'SELECT 1 AS val; SELECT 2 AS val; SELECT 3 AS val; SELECT 4 AS val; SELECT 5 AS val;';
    END TRY
    BEGIN CATCH
        SET @err = ERROR_MESSAGE();
    END CATCH
    
    IF @err NOT LIKE '%Execution returned only 5 ResultSets. 8 tables supplied.%'
    BEGIN
        EXEC tSQLt.Fail 'Unexpected error message was: ', @err;
    END;
END;
GO

CREATE PROC ResultSetCaptureTests.[test ResultSetCapture retrieves no records and throws no error if empty string specified]
AS
BEGIN
    CREATE TABLE #Actual (val INT);

    EXEC tSQLt.ResultSetCapture '', 'SELECT 1 AS val; SELECT 2 AS val; SELECT 3 AS val;';
    
    CREATE TABLE #Expected (val INT);
    
    EXEC tSQLt.AssertEqualsTable '#Actual', '#Expected';
END;
GO

CREATE PROC ResultSetCaptureTests.ResultSetCaptureHelperP
AS
BEGIN
    CREATE TABLE #t (val INT);
    INSERT INTO #t
    EXEC ResultSetCaptureTests.ResultSetCaptureHelperQ
    SELECT * FROM #t
END;
GO

CREATE PROC ResultSetCaptureTests.ResultSetCaptureHelperQ
AS
BEGIN
    SELECT 42
END;
GO

CREATE PROC ResultSetCaptureTests.[test ResultSetCaptures handles nested insert execs]
AS
BEGIN
    CREATE TABLE #Actual (val INT);
    EXEC tSQLt.ResultSetCapture '#Actual', 'EXEC ResultSetCaptureTests.ResultSetCaptureHelperP';
    
    CREATE TABLE #Expected (val INT);
    INSERT INTO #Expected
    VALUES (42)
    
    EXEC tSQLt.AssertEqualsTable '#Actual', '#Expected';
END;
GO
