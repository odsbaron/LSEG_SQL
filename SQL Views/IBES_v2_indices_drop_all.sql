
------------------------------------------------------------------------------------------------------------------------------
--                                                                                                                          --
--Non Clusetered Indices for IBES V2 tables. Drops                                                                                --
--                                                                                                                          --
------------------------------------------------------------------------------------------------------------------------------


--1. TREActRpt
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREActRpt]') AND name='<idx1_TREActRpt>')
      DROP INDEX [<idx1_TREActRpt>] ON [dbo].[TREActRpt];



--2. TREActRst
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREActRst]') AND name='<idx1_TREActRst>')
      DROP INDEX [<idx1_TREActRst>] ON [dbo].[TREActRst];



--3. TREActGoFwd
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREActGoFwd]') AND name='<idx1_TREActGoFwd>')
      DROP INDEX [<idx1_TREActGoFwd>] ON [dbo].[TREActGoFwd];



--4. TREActSurpWin
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREActSurpWin]') AND name='<idx1_TREActSurpWin>')
      DROP INDEX [<idx1_TREActSurpWin>] ON [dbo].[TREActSurpWin];



--5. TREActChg
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREActChg]') AND name='<idx1_TREActChg>')
      DROP INDEX [<idx1_TREActChg>] ON [dbo].[TREActChg];


  
-- 6. TREDetPer
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetPer]') AND name='<idx1_TREDetPer>')
      DROP INDEX [<idx1_TREDetPer>] ON [dbo].[TREDetPer];

-- 7. TREDetPer
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetPer]') AND name='<idx2_TREDetPer>')
      DROP INDEX [<idx2_TREDetPer>] ON [dbo].[TREDetPer];

            

-- 8. TREDetHzn
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetHzn]') AND name='<idx1_TREDetHzn>')
      DROP INDEX [<idx1_TREDetHzn>] ON [dbo].[TREDetHzn];

-- 9. TREDetHzn
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetHzn]') AND name='<idx2_TREDetHzn>')
      DROP INDEX [<idx2_TREDetHzn>] ON [dbo].[TREDetHzn];


 
-- 10. TREDetAper
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetAper]') AND name='<idx1_TREDetAper>')
      DROP INDEX [<idx1_TREDetAper>] ON [dbo].[TREDetAper];

-- 11. TREDetAper
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetAper]') AND name='<idx2_TREDetAper>')
      DROP INDEX [<idx2_TREDetAper>] ON [dbo].[TREDetAper];



-- 12. TREDetRestr
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetRestr]') AND name='<idx1_TREDetRestr>')
      DROP INDEX [<idx1_TREDetRestr>] ON [dbo].[TREDetRestr];

-- 13. TREDetRestr
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetRestr]') AND name='<idx2_TREDetRestr>')
      DROP INDEX [<idx2_TREDetRestr>] ON [dbo].[TREDetRestr];

 

-- 14. TREDetConfPer
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetConfPer]') AND name='<idx1_TREDetConfPer>')
      DROP INDEX [<idx1_TREDetConfPer>] ON [dbo].[TREDetConfPer];

-- 15. TREDetConfPer
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetConfPer]') AND name='<idx2_TREDetConfPer>')
      DROP INDEX [<idx2_TREDetConfPer>] ON [dbo].[TREDetConfPer];



-- 16. TREDetConfHzn
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetConfHzn]') AND name='<idx1_TREDetConfHzn>')
      DROP INDEX [<idx1_TREDetConfHzn>] ON [dbo].[TREDetConfHzn];
 
-- 17. TREDetConfHzn
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetConfHzn]') AND name='<idx2_TREDetConfHzn>')
      DROP INDEX [<idx2_TREDetConfHzn>] ON [dbo].[TREDetConfHzn];



-- 18. TREDetConfAper
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetConfAper]') AND name='<idx1_TREDetConfAper>')
      DROP INDEX [<idx1_TREDetConfAper>] ON [dbo].[TREDetConfAper];
 
-- 19. TREDetConfAper
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetConfAper]') AND name='<idx2_TREDetConfAper>')
      DROP INDEX [<idx2_TREDetConfAper>] ON [dbo].[TREDetConfAper];



-- 20. TRESumPer
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TRESumPer]') AND name='<idx1_TRESumPer>')
      DROP INDEX [<idx1_TRESumPer>] ON [dbo].[TRESumPer];



-- 21. TRESumHzn
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TRESumHzn]') AND name='<idx1_TRESumHzn>')
      DROP INDEX [<idx1_TRESumHzn>] ON [dbo].[TRESumHzn];



-- 22. TRESumAper
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TRESumAper]') AND name='<idx1_TRESumAper>')
      DROP INDEX [<idx1_TRESumAper>] ON [dbo].[TRESumAper];



-- 23. TRERecDet
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TRERecDet]') AND name='<idx1_TRERecDet>')
      DROP INDEX [<idx1_TRERecDet>] ON [dbo].[TRERecDet];
 
-- 24. TRERecDet
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TRERecDet]') AND name='<idx2_TRERecDet>')
      DROP INDEX [<idx2_TRERecDet>] ON [dbo].[TRERecDet];


 
-- 25. TRERecDetConf
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TRERecDetConf]') AND name='<idx1_TRERecDetConf>')
      DROP INDEX [<idx1_TRERecDetConf>] ON [dbo].[TRERecDetConf];

-- 26. TRERecDetConf
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TRERecDetConf]') AND name='<idx2_TRERecDetConf>')
      DROP INDEX [<idx2_TRERecDetConf>] ON [dbo].[TRERecDetConf];



-- 27. TRERecSum
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TRERecSum]') AND name='<idx1_TRERecSum>')
      DROP INDEX [<idx1_TRERecSum>] ON [dbo].[TRERecSum];
 


-- 28. TRECoverage
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TRECoverage]') AND name='<idx1_TRECoverage>')
      DROP INDEX [<idx1_TRECoverage>] ON [dbo].[TRECoverage];
 
-- 29. TRECoverage
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TRECoverage]') AND name='<idx2_TRECoverage>')
      DROP INDEX [<idx2_TRECoverage>] ON [dbo].[TRECoverage];



-- 30. TREPerIndex
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREPerIndex]') AND name='<idx1_TREPerIndex>')
      DROP INDEX [<idx1_TREPerIndex>] ON [dbo].[TREPerIndex];

-- 31. TREPerIndex
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREPerIndex]') AND name='<idx2_TREPerIndex>')
		DROP INDEX [<idx2_TREPerIndex>] ON [dbo].[TREPerIndex];



-- 32. TREPerAdvance
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREPerAdvance]') AND name='<idx1_TREPerAdvance>')
      DROP INDEX [<idx1_TREPerAdvance>] ON [dbo].[TREPerAdvance];

-- 33. TREPerAdvance
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREPerAdvance]') AND name='<idx2_TREPerAdvance>')
		DROP INDEX [<idx2_TREPerAdvance>] ON [dbo].[TREPerAdvance];



-- 34. TREInfo
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREInfo]') AND name='<idx1_TREInfo>')
		DROP INDEX [<idx1_TREInfo>] ON [dbo].[TREInfo];



-- 35. TREDetNotesPer
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetNotesPer]') AND name='<idx1_TREDetNotesPer>')
		DROP INDEX [<idx1_TREDetNotesPer>] ON [dbo].[TREDetNotesPer];

-- 36. TREDetNotesPer
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetNotesPer]') AND name='<idx2_TREDetNotesPer>')
		DROP INDEX [<idx2_TREDetNotesPer>] ON [dbo].[TREDetNotesPer];

-- 37. TREOrgNotesPer
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREOrgNotesPer]') AND name='<idx1_TREOrgNotesPer>')
		DROP INDEX [<idx1_TREOrgNotesPer>] ON [dbo].[TREOrgNotesPer];



-- 38. TREDetNotesHzn
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetNotesHzn]') AND name='<idx1_TREDetNotesHzn>')
		DROP INDEX [<idx1_TREDetNotesHzn>] ON [dbo].[TREDetNotesHzn];

-- 39. TREDetNotesHzn
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetNotesHzn]') AND name='<idx2_TREDetNotesHzn>')
		DROP INDEX [<idx2_TREDetNotesHzn>] ON [dbo].[TREDetNotesHzn];



-- 40. TREDetNotesAper
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetNotesAper]') AND name='<idx1_TREDetNotesAper>')
		DROP INDEX [<idx1_TREDetNotesAper>] ON [dbo].[TREDetNotesAper];

-- 41. TREDetNotesAper
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREDetNotesAper]') AND name='<idx2_TREDetNotesAper>')
		DROP INDEX [<idx2_TREDetNotesAper>] ON [dbo].[TREDetNotesAper];

-- 42. TREOrgNotesAper
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREOrgNotesAper]') AND name='<idx1_TREOrgNotesAper>')
		DROP INDEX [<idx1_TREOrgNotesAper>] ON [dbo].[TREOrgNotesAper];



-- 43. TREOrgNotesHzn
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TREOrgNotesHzn]') AND name='<idx1_TREOrgNotesHzn>')
		DROP INDEX [<idx1_TREOrgNotesHzn>] ON [dbo].[TREOrgNotesHzn];


-- SMART Estimate Tables
-- 44. TRESmartSumPer
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TRESmartSumPer]') AND name='<idx1_TRESmartSumPer>')
		DROP INDEX [<idx1_TRESmartSumPer>] ON [dbo].[TRESmartSumPer];

-- 45. TRESmartDetPer
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TRESmartDetPer]') AND name='<idx1_TRESmartDetPer>')
		DROP INDEX [<idx1_TRESmartDetPer>] ON [dbo].[TRESmartDetPer];

-- 46. TRESmartDetPer
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TRESmartDetPer]') AND name='<idx2_TRESmartDetPer>')
		DROP INDEX [<idx2_TRESmartDetPer>] ON [dbo].[TRESmartDetPer];

-- 47. TRESmartClusterPer
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[TRESmartClusterPer]') AND name='<idx1_TRESmartClusterPer>')
		DROP INDEX [<idx1_TRESmartClusterPer>] ON [dbo].[TRESmartClusterPer];


--other indices:

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[PermSecMapX]') AND name='<idx1_PermSecMapX>')
		DROP INDEX [<idx1_PermSecMapX>] ON [dbo].[PermSecMapX];
GO



