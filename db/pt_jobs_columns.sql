-- PT_JOBS holds the PlanetTogether "Jobs" publish ("Jobs Data" export): one row per job, for example
-- Job 4,515 "51019C-12400-0001". Its manufacturing orders are in PT_MANUFACTURING_ORDERS.
--
-- PT_JOBS already exists (db/pt_jobs_load.sql). This adds any column of the Jobs Data export that the
-- table does not have yet, so the Jobs import on page 5 stores every column. Nothing is dropped or
-- changed, and it is safe to re-run. Run as WKSP_WKSPDATAPULSE, before db/pt_import.sql.
--
-- Note: until the Jobs file is imported again, PT_JOBS may still hold manufacturing-order rows that were
-- loaded into it by mistake. The Jobs import replaces them (it clears every row that is not MANUAL).
set define off

declare
  type t_col is record (n varchar2(128), t varchar2(60));
  type t_cols is table of t_col;
  l_cols t_cols := t_cols();
  procedure c (p_n varchar2, p_t varchar2) is
  begin
    l_cols.extend; l_cols(l_cols.count).n := p_n; l_cols(l_cols.count).t := p_t;
  end c;
  l_n pls_integer;
begin
  c('PUBLISHDATE', 'DATE');
  c('INSTANCEID', 'VARCHAR2(4000 CHAR)');
  c('JOBID', 'NUMBER');
  c('CUSTOMERS', 'VARCHAR2(4000 CHAR)');
  c('ENTRYDATE', 'DATE');
  c('NEEDDATETIME', 'DATE');
  c('CLASSIFICATION', 'VARCHAR2(4000 CHAR)');
  c('COMMITMENT', 'VARCHAR2(4000 CHAR)');
  c('HOT', 'NUMBER');
  c('HOTREASON', 'VARCHAR2(4000 CHAR)');
  c('IMPORTANCE', 'NUMBER');
  c('CANCELLED', 'NUMBER');
  c('LATEPENALTYCOST', 'NUMBER');
  c('MAXEARLYDELIVERYDAYS', 'NUMBER');
  c('PRIORITY', 'NUMBER');
  c('TYPE', 'VARCHAR2(4000 CHAR)');
  c('REVENUE', 'NUMBER');
  c('PROFIT', 'NUMBER');
  c('SCHEDULED', 'NUMBER');
  c('SCHEDULEDSTARTDATETIME', 'DATE');
  c('SCHEDULEDENDDATETIME', 'DATE');
  c('LEADRESOURCE', 'VARCHAR2(4000 CHAR)');
  c('STARTSINDAYS', 'NUMBER');
  c('LATENESSDAYS', 'NUMBER');
  c('LATE', 'NUMBER');
  c('OVERDUE', 'NUMBER');
  c('DESCRIPTION', 'VARCHAR2(4000 CHAR)');
  c('NOTES', 'VARCHAR2(4000 CHAR)');
  c('FINISHED', 'NUMBER');
  c('NAME', 'VARCHAR2(4000 CHAR)');
  c('DONOTDELETE', 'NUMBER');
  c('EXTERNALID', 'VARCHAR2(4000 CHAR)');
  c('LOCKED', 'VARCHAR2(4000 CHAR)');
  c('ANCHORED', 'VARCHAR2(4000 CHAR)');
  c('ORDERNUMBER', 'VARCHAR2(4000 CHAR)');
  c('ONHOLD', 'VARCHAR2(4000 CHAR)');
  c('ONHOLDREASON', 'VARCHAR2(4000 CHAR)');
  c('TEMPLATE', 'NUMBER');
  c('CUSTOMEREMAIL', 'VARCHAR2(4000 CHAR)');
  c('AGENTEMAIL', 'VARCHAR2(4000 CHAR)');
  c('DONOTSCHEDULE', 'NUMBER');
  c('COLORCODE', 'VARCHAR2(4000 CHAR)');
  c('ENTRYMETHOD', 'VARCHAR2(4000 CHAR)');
  c('HOLDUNTIL', 'DATE');
  c('PERCENTFINISHED', 'NUMBER');
  c('SCHEDULEDSTATUS', 'VARCHAR2(4000 CHAR)');
  c('STANDARDHOURS', 'NUMBER');
  c('BOTTLENECKS', 'VARCHAR2(4000 CHAR)');
  c('CANSPANPLANTS', 'NUMBER');
  c('COMMITMENTPRESERVED', 'NUMBER');
  c('DONOTDELETEPRESERVED', 'NUMBER');
  c('DONOTSCHEDULEPRESERVED', 'NUMBER');
  c('EARLIESTDELIVERY', 'DATE');
  c('ENTEREDTODAY', 'NUMBER');
  c('EXPECTEDRUNHOURS', 'NUMBER');
  c('EXPECTEDSETUPHOURS', 'NUMBER');
  c('FAILEDTOSCHEDULEREASON', 'VARCHAR2(4000 CHAR)');
  c('HOLD', 'NUMBER');
  c('HOLDREASON', 'VARCHAR2(4000 CHAR)');
  c('LABORCOST', 'NUMBER');
  c('MACHINECOST', 'NUMBER');
  c('MATERIALCOST', 'NUMBER');
  c('OVERDUEDAYS', 'NUMBER');
  c('PERCENTOFSTANDARDHRS', 'NUMBER');
  c('PERCENTOVERSTANDARDHRS', 'NUMBER');
  c('PRODUCT', 'VARCHAR2(4000 CHAR)');
  c('PRODUCTDESCRIPTION', 'VARCHAR2(4000 CHAR)');
  c('QTY', 'NUMBER');
  c('REPORTEDRUNHOURS', 'NUMBER');
  c('REPORTEDSETUPHOURS', 'NUMBER');
  c('SCHEDULINGHOURS', 'NUMBER');
  c('STARTED', 'NUMBER');
  c('THROUGHPUT', 'NUMBER');
  c('SHIPPINGCOST', 'NUMBER');
  c('EXPECTEDLATEPENALTYCOST', 'NUMBER');
  c('SUBCONTRACTCOST', 'NUMBER');
  c('TOTALCOST', 'NUMBER');
  c('PRINTED', 'NUMBER');
  c('INVOICED', 'NUMBER');
  c('SHIPPED', 'VARCHAR2(4000 CHAR)');
  c('DESTINATION', 'VARCHAR2(4000 CHAR)');
  c('REVIEWED', 'NUMBER');
  c('PERCENTOFMATERIALSAVAILABLE', 'NUMBER');
  c('SUCCESSORORDERNUMBERS', 'VARCHAR2(4000 CHAR)');
  c('RESOURCENAMES', 'VARCHAR2(4000 CHAR)');
  c('LOWLEVELCODE', 'NUMBER');
  for i in 1 .. l_cols.count loop
    select count(*) into l_n from user_tab_cols where table_name = 'PT_JOBS' and column_name = l_cols(i).n;
    if l_n = 0 then
      execute immediate 'alter table pt_jobs add (' || l_cols(i).n || ' ' || l_cols(i).t || ')';
      dbms_output.put_line('Added PT_JOBS.' || l_cols(i).n);
    end if;
  end loop;
end;
/