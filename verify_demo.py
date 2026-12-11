"""Run the actual T-SQL scripts and check business invariants against the fixture."""
import argparse
from decimal import Decimal
from pathlib import Path
import subprocess
import re

ROOT = Path(__file__).resolve().parent

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--server', default='lpc:localhost')
    args=p.parse_args()
    base=['sqlcmd','-S',args.server,'-E','-b','-r','1','-l','15','-f','65001','-h','-1','-W','-s','|']
    def run(extra):
        r=subprocess.run(base+extra,capture_output=True,encoding='utf-8',errors='replace')
        if r.returncode: raise RuntimeError(r.stdout+'\n'+r.stderr)
        return r.stdout
    results={}
    for path in sorted((ROOT/'exercises').glob('*.sql')):
        results[path.name]=run(['-i',str(path)])
        print('Executed:',path.name)
    def rows(name):
        return [[v.strip() for v in x.split('|')] for x in results[name].splitlines() if x.strip()]
    # Mixed-channel P002 must qualify; inactive-only Marketplace variants must not.
    assert [r[0] for r in rows('06_marketplace_variants.sql')]==['P001','P002']
    sales=rows('07_sales_reporting.sql')
    assert len(sales)==6, sales
    assert sum(Decimal(r[9]) for r in sales)==Decimal('14')
    assert sum(Decimal(r[10]) for r in sales)==Decimal('117')
    merged=[r for r in sales if r[0]=='2026-12-01' and r[3]=='I010' and r[1]=='1']
    assert len(merged)==1 and Decimal(merged[0][9])==5 and Decimal(merged[0][10])==56
    assert any(r[3]=='I040' and r[11]=='NULL' and r[12]=='1' for r in sales)
    # Source labels NKA must survive the example's rolled-back update.
    nka=run(['-d','SQLPortfolioDemo','-Q',"SET NOCOUNT ON; SELECT COUNT(*) FROM dbo.Patients WHERE allergies=N'NKA';"])
    assert nka.strip()=='2', nka
    assert 'C003' in results['03_customer_product_joins.sql']
    customer_rows=[r for r in rows('04_customer_order_summary.sql') if len(r)==4]
    assert len(customer_rows)==4, customer_rows
    assert '30|Unsold product' in results['05_product_activity.sql']
    # Test the actual report guard with an ambiguous metadata record, then roll back.
    body=(ROOT/'exercises'/'07_sales_reporting.sql').read_text(encoding='utf-8')
    body=re.sub(r'(?im)^\s*(?:USE SQLPortfolioDemo;|GO)\s*$', '', body)
    probe="""USE SQLPortfolioDemo; SET NOCOUNT ON; SET XACT_ABORT OFF;
BEGIN TRANSACTION;
INSERT FMK.ExtraData VALUES (99,10,N'SG.Inventory.ItemManagement.Common.DsItem',0.5);
DECLARE @rejected bit=0;
BEGIN TRY
"""+body+"""
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 51001
    BEGIN
        IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
        THROW;
    END;
    SET @rejected=1;
END CATCH;
IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
IF @rejected<>1 THROW 51002, 'Duplicate metadata was not rejected', 1;
SELECT 'Duplicate metadata rejected; fixture restored.';
"""
    assert 'Duplicate metadata rejected' in run(['-Q',probe])
    print('PASS: seven scripts; marketplace eligibility; sales totals/grain; missing weight; customer identity; update rollback; duplicate metadata guard.')

if __name__=='__main__':
    main()
