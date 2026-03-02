
------------------------------------------------------------------------------------------------------------------------------
--                                                                                                                          --
--Non Clusetered Indices for IBES V2 tables.                                                                                --
--                                                                                                                          --
------------------------------------------------------------------------------------------------------------------------------


--1. TREActRpt
      CREATE NONCLUSTERED INDEX [<idx1_TREActRpt>]
            ON [dbo].[TREActRpt] ([EstPermID],[Measure],[Pertype],[PerEndDate],[EffectiveDate],[ExpireDate],[IsParent],[FYEMonth]);



--2. TREActRst
      CREATE NONCLUSTERED INDEX [<idx1_TREActRst>]
            ON [dbo].[TREActRst] ([EstPermID],[Measure],[Pertype],[PerEndDate],[EffectiveDate],[ExpireDate],[IsParent],[FYEMonth]);



--3. TREActGoFwd
      CREATE NONCLUSTERED INDEX [<idx1_TREActGoFwd>]
            ON [dbo].[TREActGoFwd] ([EstPermID],[Measure],[Pertype],[PerEndDate],[EffectiveDate],[ExpireDate],[IsParent],[FYEMonth]);



--4. TREActSurpWin
      CREATE NONCLUSTERED INDEX [<idx1_TREActSurpWin>]
            ON [dbo].[TREActSurpWin] ([EstPermID],[Measure],[Pertype],[WinType],[WinLength],[PerEndDate],[IsParent],[FYEMonth]);



--5. TREActChg
      CREATE NONCLUSTERED INDEX [<idx1_TREActChg>]
            ON [dbo].[TREActChg] ([EstPermID],[Measure],[Pertype],[WinType],[WinLength],[PerEndDate],[IsParent],[FYEMonth]);


 
-- 6. TREDetPer
      CREATE NONCLUSTERED INDEX [<idx1_TREDetPer>]
            ON [dbo].[TREDetPer] ([EstPermID],[Measure],[Pertype],[PerEndDate],[BrokerID],[DomainAction],[EffectiveDate],[ExpireDate],[IsParent],[FYEMonth]);
 
-- 7. TREDetPer
      CREATE NONCLUSTERED INDEX [<idx2_TREDetPer>]
            ON [dbo].[TREDetPer] ([EstPermID],[Measure],[Pertype],[PerEndDate],[EffectiveDate],[ExpireDate],[DomainAction],[BrokerID],[IsParent],[FYEMonth]);
   
            

-- 8. TREDetHzn
      CREATE NONCLUSTERED INDEX [<idx1_TREDetHzn>]
            ON [dbo].[TREDetHzn] ([EstPermID],[Measure],[Pertype],[PerLength],[BrokerID],[DomainAction],[EffectiveDate],[ExpireDate],[IsParent]);
 
-- 9. TREDetHzn
      CREATE NONCLUSTERED INDEX [<idx2_TREDetHzn>]
            ON [dbo].[TREDetHzn] ([EstPermID],[Measure],[Pertype],[PerLength],[EffectiveDate],[ExpireDate],[DomainAction],[BrokerID],[IsParent]);
 

 
-- 10. TREDetAper
      CREATE NONCLUSTERED INDEX [<idx1_TREDetAper>]
            ON [dbo].[TREDetAper] ([EstPermID],[Measure],[Pertype],[BrokerID],[DomainAction],[EffectiveDate],[ExpireDate],[IsParent]);
 
-- 11. TREDetAper
      CREATE NONCLUSTERED INDEX [<idx2_TREDetAper>]
            ON [dbo].[TREDetAper] ([EstPermID],[Measure],[Pertype],[EffectiveDate],[ExpireDate],[DomainAction],[BrokerID],[IsParent]);



-- 12. TREDetRestr
      CREATE NONCLUSTERED INDEX [<idx1_TREDetRestr>]
            ON [dbo].[TREDetRestr] ([EstPermID],[BrokerID],[EffectiveDate],[ExpireDate]);

-- 13. TREDetRestr
      CREATE NONCLUSTERED INDEX [<idx2_TREDetRestr>]
            ON [dbo].[TREDetRestr] ([EstPermID],[EffectiveDate],[ExpireDate],[BrokerID]);

 

-- 14. TREDetConfPer
      CREATE NONCLUSTERED INDEX [<idx1_TREDetConfPer>]
            ON [dbo].[TREDetConfPer] ([EstPermID],[Measure],[PerType],[PerEndDate],[BrokerID],[DomainAction],[ConfirmDate],[ExpireDate],[EstEffectiveDate],[IsParent],[FYEMonth]);

-- 15. TREDetConfPer
      CREATE NONCLUSTERED INDEX [<idx2_TREDetConfPer>]
            ON [dbo].[TREDetConfPer] ([EstPermID],[Measure],[PerType],[PerEndDate],[ConfirmDate],[ExpireDate],[DomainAction],[BrokerID],[EstEffectiveDate],[IsParent],[FYEMonth]);



-- 16. TREDetConfHzn
      CREATE NONCLUSTERED INDEX [<idx1_TREDetConfHzn>]
            ON [dbo].[TREDetConfHzn] ([EstPermID],[Measure],[PerType],[PerLength],[BrokerID],[DomainAction],[ConfirmDate],[ExpireDate],[EstEffectiveDate],[IsParent]);

-- 17. TREDetConfHzn
      CREATE NONCLUSTERED INDEX [<idx2_TREDetConfHzn>]
            ON [dbo].[TREDetConfHzn] ([EstPermID],[Measure],[PerType],[PerLength],[ConfirmDate],[ExpireDate],[DomainAction],[BrokerID],[EstEffectiveDate],[IsParent]);



-- 18. TREDetConfAper
      CREATE NONCLUSTERED INDEX [<idx1_TREDetConfAper>]
            ON [dbo].[TREDetConfAper] ([EstPermID],[Measure],[PerType],[BrokerID],[DomainAction],[ConfirmDate],[ExpireDate],[EstEffectiveDate],[IsParent]);

-- 19. TREDetConfAper
      CREATE NONCLUSTERED INDEX [<idx2_TREDetConfAper>]
            ON [dbo].[TREDetConfAper] ([EstPermID],[Measure],[PerType],[ConfirmDate],[ExpireDate],[DomainAction],[BrokerID],[EstEffectiveDate],[IsParent]);



-- 20. TRESumPer
      CREATE NONCLUSTERED INDEX [<idx1_TRESumPer>]
            ON [dbo].[TRESumPer] ([EstPermID],[Measure],[Pertype],[PerEndDate],[EffectiveDate],[ExpireDate],[IsParent],[FYEMonth]);



-- 21. TRESumHzn
      CREATE NONCLUSTERED INDEX [<idx1_TRESumHzn>]
            ON [dbo].[TRESumHzn] ([EstPermID],[Measure],[Pertype],[PerLength],[EffectiveDate],[ExpireDate],[IsParent]);



-- 22. TRESumAper
      CREATE NONCLUSTERED INDEX [<idx1_TRESumAper>]
            ON [dbo].[TRESumAper] ([EstPermID],[Measure],[Pertype],[EffectiveDate],[ExpireDate],[IsParent]);



-- 23. TRERecDet
      CREATE NONCLUSTERED INDEX [<idx1_TRERecDet>]
            ON [dbo].[TRERecDet] ([EstPermID],[BrokerID],[DomainAction],[EffectiveDate],[ExpireDate]);
 
-- 24. TRERecDet
      CREATE NONCLUSTERED INDEX [<idx2_TRERecDet>]
            ON [dbo].[TRERecDet] ([EstPermID],[EffectiveDate],[ExpireDate],[DomainAction],[BrokerID]);


 
-- 25. TRERecDetConf
      CREATE NONCLUSTERED INDEX [<idx1_TRERecDetConf>]
            ON [dbo].[TRERecDetConf] ([EstPermID],[BrokerID],[DomainAction],[ConfirmDate],[ExpireDate],[RecEffectiveDate]);

-- 26. TRERecDetConf
      CREATE NONCLUSTERED INDEX [<idx2_TRERecDetConf>]
            ON [dbo].[TRERecDetConf] ([EstPermID],[ConfirmDate],[ExpireDate],[DomainAction],[BrokerID],[RecEffectiveDate]);



-- 27. TRERecSum
      CREATE NONCLUSTERED INDEX [<idx1_TRERecSum>]
            ON [dbo].[TRERecSum] ([EstPermID],[EffectiveDate],[ExpireDate]);



-- 28. TRECoverage
      CREATE NONCLUSTERED INDEX [<idx1_TRECoverage>]
            ON [dbo].[TRECoverage] ([EstPermID],[BrokerID],[StartDate],[EndDate],[AnalystUID]);
 
-- 29. TRECoverage
      CREATE NONCLUSTERED INDEX [<idx2_TRECoverage>]
            ON [dbo].[TRECoverage] ([BrokerID],[StartDate],[EndDate],[EstPermID],[AnalystUID]);



-- 30. TREPerIndex
      CREATE NONCLUSTERED INDEX [<idx1_TREPerIndex>]
            ON [dbo].[TREPerIndex] ([EstPermID],[Periodicity],[Pertype],[PerEndDate],[PerLength],[EffectiveDate],[ExpireDate],[FYEMonth]);

-- 31. TREPerIndex
		CREATE NONCLUSTERED INDEX [<idx2_TREPerIndex>]
			ON [dbo].[TREPerIndex] ([EstPermID],[Periodicity],[Pertype],[EffectiveDate],[ExpireDate],[PerEndDate],[PerLength],[FYEMonth]);



-- 32. TREPerAdvance
      CREATE NONCLUSTERED INDEX [<idx1_TREPerAdvance>]
            ON [dbo].[TREPerAdvance] ([EstPermID],[Periodicity],[Pertype],[PerEndDate],[PerLength],[EffectiveDate],[ExpireDate],[FYEMonth]);

-- 33. TREPerAdvance
		CREATE NONCLUSTERED INDEX [<idx2_TREPerAdvance>]
			ON [dbo].[TREPerAdvance] ([EstPermID],[Periodicity],[Pertype],[EffectiveDate],[ExpireDate],[PerEndDate],[PerLength],[FYEMonth]);



-- 34. TREInfo
		CREATE NONCLUSTERED INDEX [<idx1_TREInfo>]
			ON [dbo].[TREInfo] ([IBESTicker]);



-- 35. TREDetNotesPer
		CREATE NONCLUSTERED INDEX [<idx1_TREDetNotesPer>]
			ON [dbo].[TREDetNotesPer] ([EstPermID],[Measure],[PerType],[PerEndDate],[BrokerID],[EffectiveDate],[IsParent],[FYEMonth],[NoteType]);

-- 36. TREDetNotesPer
		CREATE NONCLUSTERED INDEX [<idx2_TREDetNotesPer>]
			ON [dbo].[TREDetNotesPer] ([EstPermID],[Measure],[PerType],[PerEndDate],[EffectiveDate],[BrokerID],[IsParent],[FYEMonth],[NoteType]);

-- 37. TREOrgNotesPer
		CREATE NONCLUSTERED INDEX [<idx1_TREOrgNotesPer>]
			ON [dbo].[TREOrgNotesPer] ([EstPermID],[Measure],[PerType],[PerEndDate],[EffectiveDate],[IsParent],[FYEMonth],[OrgNoteCategory],[OrgNoteType]);



-- 38. TREDetNotesHzn
		CREATE NONCLUSTERED INDEX [<idx1_TREDetNotesHzn>]
			ON [dbo].[TREDetNotesHzn] ([EstPermID],[Measure],[PerType],[PerLength],[BrokerID],[EffectiveDate],[IsParent],[NoteType]);

-- 39. TREDetNotesHzn
		CREATE NONCLUSTERED INDEX [<idx2_TREDetNotesHzn>]
			ON [dbo].[TREDetNotesHzn] ([EstPermID],[Measure],[PerType],[PerLength],[EffectiveDate],[BrokerID],[IsParent],[NoteType]);



-- 40. TREDetNotesAper
		CREATE NONCLUSTERED INDEX [<idx1_TREDetNotesAper>]
			ON [dbo].[TREDetNotesAper] ([EstPermID],[Measure],[PerType],[BrokerID],[EffectiveDate],[IsParent],[NoteType]);

-- 41. TREDetNotesAper
		CREATE NONCLUSTERED INDEX [<idx2_TREDetNotesAper>]
			ON [dbo].[TREDetNotesAper] ([EstPermID],[Measure],[PerType],[EffectiveDate],[BrokerID],[IsParent],[NoteType]);

-- 42. TREOrgNotesAper
		CREATE NONCLUSTERED INDEX [<idx1_TREOrgNotesAper>]
			ON [dbo].[TREOrgNotesAper] ([EstPermID],[Measure],[PerType],[EffectiveDate],[IsParent],[OrgNoteCategory],[OrgNoteType]);



-- 43. TREOrgNotesHzn
		CREATE NONCLUSTERED INDEX [<idx1_TREOrgNotesHzn>]
			ON [dbo].[TREOrgNotesHzn] ([EstPermID],[Measure],[PerType],[PerLength],[EffectiveDate],[IsParent],[OrgNoteCategory],[OrgNoteType]);


-- SMART Estimate Tables

-- 44. TRESmartSumPer
		CREATE NONCLUSTERED INDEX [<idx1_TRESmartSumPer>]
            ON [dbo].[TRESmartSumPer] ([EstPermID],[Measure],[Pertype],[PerEndDate],[EffectiveDate],[ExpireDate],[IsParent],[FYEMonth])

-- 45. TRESmartDetPer
		CREATE NONCLUSTERED INDEX [<idx1_TRESmartDetPer>]
			ON [dbo].[TRESmartDetPer] ([EstPermID],[Measure],[PerType],[PerEndDate],[BrokerID],[EffectiveDate],[ExpireDate],[IsParent],[FYEMonth])

-- 46. TRESmartDetPer
		CREATE NONCLUSTERED INDEX [<idx2_TRESmartDetPer>]
			ON [dbo].[TRESmartDetPer] ([EstPermID],[Measure],[PerType],[PerEndDate],[EffectiveDate],[ExpireDate],[BrokerID],[IsParent],[FYEMonth])

-- 47. TRESmartClusterPer
		CREATE NONCLUSTERED INDEX [<idx1_TRESmartClusterPer>]
			ON [dbo].[TRESmartClusterPer] ([EstPermID],[Measure],[PerType],[PerEndDate],[EffectiveDate],[ExpireDate],[IsParent],[FYEMonth])



--other indices:

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[PermSecMapX]') AND name='<idx1_PermSecMapX>')
		DROP INDEX [<idx1_PermSecMapX>] ON [dbo].[PermSecMapX];

		CREATE NONCLUSTERED INDEX [<idx1_PermSecMapX>]
			ON [dbo].[PermSecMapX] ([EntType])
			INCLUDE ([RegCode],[SecCode],[Rank],[EntPermID])
GO











