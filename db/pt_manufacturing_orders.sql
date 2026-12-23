-- PT_MANUFACTURING_ORDERS: the PlanetTogether "Manufacturing Orders" publish ("MO Data" export),
-- every column as it is. One job (PT_JOBS) has many manufacturing orders; one manufacturing order
-- has many operations (PT_JOB_OPERATIONS.MANUFACTURINGORDERID).
--
--   Job (PT_JOBS, "Jobs Data")  ->  Manufacturing Order (this table)  ->  Operation (PT_JOB_OPERATIONS)
--
-- Run as WKSP_WKSPDATAPULSE. Safe to re-run. Order of the whole change (see also the other files):
--   1. db/pt_jobs_columns.sql          make PT_JOBS hold the Jobs Data export
--   2. db/pt_manufacturing_orders.sql  this file
--   3. db/pt_import.sql                importer for the three exports
--   4. db/pt_gantt_edit.sql            triggers (operations pick up their job from the manufacturing order)
--   5. db/pt_gantt_view.sql            PT_ACTIVITIES_V: Job > Manufacturing Order > Operation
--   then deploy the app, and import on page 5 in this order: Jobs, Manufacturing Orders, Operations.
--   (Importing Jobs also clears the manufacturing-order rows that were loaded into PT_JOBS before.)
--
-- Column types were taken from the 23 Dec 2026 export. Rows added on page 5 get INSTANCEID = 'MANUAL'
-- and are kept when a new export is imported.
-- Rollback: DROP TABLE pt_manufacturing_orders; DROP SEQUENCE pt_manufacturing_orders_seq;
set define off

create table if not exists pt_manufacturing_orders (
  PUBLISHDATE                             DATE,
  INSTANCEID                              VARCHAR2(4000 CHAR),
  JOBID                                   NUMBER,
  MANUFACTURINGORDERID                    NUMBER not null,
  NAME                                    VARCHAR2(4000 CHAR),
  REQUIREDQTY                             NUMBER,
  EXPECTEDFINISHQTY                       NUMBER,
  DESCRIPTION                             VARCHAR2(4000 CHAR),
  PRODUCTNAME                             VARCHAR2(4000 CHAR),
  PRODUCTDESCRIPTION                      VARCHAR2(4000 CHAR),
  RELEASED                                NUMBER,
  RELEASEDATE                             DATE,
  NOTES                                   VARCHAR2(4000 CHAR),
  SCHEDULED                               NUMBER,
  SCHEDULEDSTART                          DATE,
  SCHEDULEDEND                            DATE,
  CANSPANPLANTS                           NUMBER,
  CURRENTPATHID                           NUMBER,
  DEFAULTPATHID                           NUMBER,
  FAMILY                                  VARCHAR2(4000 CHAR),
  FINISHED                                NUMBER,
  FROZEN                                  VARCHAR2(4000 CHAR),
  ONHOLD                                  VARCHAR2(4000 CHAR),
  HOLDREASON                              VARCHAR2(4000 CHAR),
  LATE                                    NUMBER,
  LATENESSDAYS                            NUMBER,
  LEADTIMEDAYS                            NUMBER,
  LOCKED                                  VARCHAR2(4000 CHAR),
  LOCKEDPLANTID                           NUMBER,
  UOM                                     VARCHAR2(4000 CHAR),
  EXTERNALID                              VARCHAR2(4000 CHAR),
  ANCHORED                                VARCHAR2(4000 CHAR),
  BREAKOFFSOURCEMONAME                    VARCHAR2(4000 CHAR),
  COPYROUTINGFROMTEMPLATE                 NUMBER,
  HOLDUNTIL                               DATE,
  ISBREAKOFF                              NUMBER,
  NEEDDATE                                DATE,
  PERCENTFINISHED                         NUMBER,
  PRODUCTCOLOR                            VARCHAR2(4000 CHAR),
  USEMONEEDDATE                           NUMBER,
  STANDARDHOURS                           NUMBER,
  BOTTLENECKS                             VARCHAR2(4000 CHAR),
  DEFAULTPATHNAME                         VARCHAR2(4000 CHAR),
  EXPECTEDRUNHOURS                        NUMBER,
  EXPECTEDSETUPHOURS                      NUMBER,
  HOLD                                    NUMBER,
  ISRELEASED                              NUMBER,
  LABORCOST                               NUMBER,
  LOCKEDPLANTNAME                         VARCHAR2(4000 CHAR),
  MACHINECOST                             NUMBER,
  MATERIALCOST                            NUMBER,
  MONEEDDATE                              NUMBER,
  PRESERVEREQUIREDQTY                     NUMBER,
  RELEASEDATETIME                         DATE,
  REPORTEDRUNHOURS                        NUMBER,
  REPORTEDSETUPHOURS                      NUMBER,
  REQUESTEDQTY                            NUMBER,
  SCHEDULINGHOURS                         NUMBER,
  AUTOJOINGROUP                           VARCHAR2(4000 CHAR),
  SPLIT                                   NUMBER,
  SPLITCOUNT                              NUMBER,
  SPLITFROMMANUFACTURINGORDERID           VARCHAR2(4000 CHAR),
  STARTED                                 NUMBER,
  LOCKTOCURRENTALTERNATEPATH              NUMBER,
  DBRSHIPPINGBUFFEROVERRIDE               NUMBER,
  DBRRELEASEDATE                          DATE,
  DBRSHIPPINGDUEDATE                      DATE,
  DBRBUFFERHRS                            VARCHAR2(4000 CHAR),
  SHIPPINGBUFFERCURRENTPENETRATIONPERCENT NUMBER,
  SHIPPINGBUFFERPROJECTEDPENETRATIONPERCENT NUMBER,
  DRUMBUFFERPROJECTEDPENETRATIONPERCENT   NUMBER,
  DRUMBUFFERCURRENTPENETRATIONPERCENT     NUMBER,
  constraint pt_manufacturing_orders_pk primary key (manufacturingorderid)
);

create index if not exists pt_manufacturing_orders_job_ix on pt_manufacturing_orders (jobid);

-- Manual ids start far above PlanetTogether's.
create sequence if not exists pt_manufacturing_orders_seq start with 1000000;

create or replace trigger pt_manufacturing_orders_biu
  before insert or update on pt_manufacturing_orders
  for each row
begin
  if inserting then
    :new.manufacturingorderid := nvl(:new.manufacturingorderid, pt_manufacturing_orders_seq.nextval);
    :new.instanceid  := nvl(:new.instanceid, 'MANUAL');
    :new.publishdate := nvl(:new.publishdate, sysdate);
    :new.scheduled   := nvl(:new.scheduled, 1);
  end if;
  :new.externalid := trim(:new.externalid);
  :new.name       := trim(:new.name);
end;
/