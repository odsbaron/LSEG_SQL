/*
      I/B/E/S PIT Broker Mapping
      ------------------------------------------------------------------------------
      These queries provide mapping examples, mapping IBES PIT brokers to both
      IBES v1 and IBES v2

      MAINTENANCE LOG
      DATE              DEVELOPER               ACTION            NOTES
      ------------------------------------------------------------------------------
      04/2023           Andrew Jacobs		   CREATED

*/
-- IBES v1 Broker Mapping
SELECT brkmap.BrokerCode pit_BrokerCode, brk.Code v1_BrokerCode, brkmap.BrokerName, brk.RegCode -- 1 = US, 0 = Int'l
FROM IBESPITBrokerMap brkmap
JOIN(
        SELECT ib.Code, ib.Name, ib.ID, 1 RegCode FROM IBDBrk ib UNION ALL SELECT *, 0 RegCode FROM IBGDBrk gbrkr
    ) brk ON brk.ID = brkmap.BrokerID

-- IBES v2 Broker Mapping
SELECT brkmap.BrokerCode pit_BrokerCode, brkmap.BrokerID pit_BrokerID, brkr.BrokerID v2_BrokerID, brkmap.BrokerName
FROM IBESPITBrokerMap brkmap
LEFT JOIN TRECode brk ON CAST(brk.Description AS int) = brkmap.BrokerCode AND brk.CodeType = 40
LEFT JOIN TREBrokers brkr ON brkr.BrokerID = brk.Code