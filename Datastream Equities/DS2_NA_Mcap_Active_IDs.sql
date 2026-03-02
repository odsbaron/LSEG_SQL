/*
      Datastream Market Cap
      --------------------------------------------
      This query query returns all securities in SecMstrX that are active and common stock using Datastream and
      calculates market cap based on most recent share and price date.  It filters out penny stocks.
                  
      MAINTENANCE LOG
      Date              Developer         Action            Notes
      ------------------------------------------------------------------------------
      2013-07-18        BWALLER                 CREATED

*/

SELECT      MR.ID
,           MR.NAME
,           MR.CUSIP
,           O.INFOCODE
,           P.MARKETDATE AS 'PRICEDATE'
,           P.CLOSE_
,           S.EVENTDATE AS 'SHAREDATE'
,           S.NUMSHRS
,           S.NUMSHRS * P.CLOSE_ AS 'MARKETCAP'
FROM  SECMSTRX MR
JOIN  SECMAPX MP
      ON    MR.SECCODE = MP.SECCODE
      AND   MP.VENTYPE = 33 --DATASTREAM2
      AND MR.TYPE_ = 1
      AND MP.RANK = 1
JOIN  DS2CTRYQTINFO O
      ON    O.INFOCODE = MP.VENCODE
JOIN  DS2PRIMQTPRC P
      ON    P.INFOCODE = O.INFOCODE
      AND P.MARKETDATE = (SELECT MAX(MARKETDATE) FROM DS2PRIMQTPRC WHERE INFOCODE = O.INFOCODE)
JOIN  DS2NUMSHARES S
      ON    S.INFOCODE = O.INFOCODE
      AND S.EVENTDATE = (SELECT MAX(EVENTDATE) FROM DS2NUMSHARES WHERE INFOCODE = O.INFOCODE)

WHERE O.STATUSCODE = 'A'
AND O.TYPECODE = 'EQ'
AND (S.NUMSHRS * P.CLOSE_) IS NOT NULL
AND P.CLOSE_ > 1
AND S.NUMSHRS > 1