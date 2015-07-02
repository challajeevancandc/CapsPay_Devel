/**
 * Admin's setup - FeeType model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.FeeType', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'feeType'
			},
			{
				name : 'description'
			},
			{
				name : 'acctCode'
			},
			{
				name : 'rate'
			},
			{
				name : 'rateType'
			},
			{
				name : 'overheadType'
			},
			{
				name : 'overheadTypeCc'
			},
			{
				name : 'overheadTypeUf'
			},
			{
				name : 'isCalcTaxableGross'
			},
			{
				name : 'isCalcNonTaxGross'
			},
			{
				name : 'isCalcTaxableExpenses'
			},
			{
				name : 'isCalcNonTaxExpenses'
			},
			{
				name : 'isCalcTaxes'
			},
			{
				name : 'isCalcUnion'
			},
			{
				name : 'isCalcWc'
			},
			{
				name : 'isBasedOnWc'
			},
			{
				name : 'isLocal'
			},
			{
				name : 'isState'
			},
			{
				name : 'notBeforeClientPayrollWeeks'
			},
			{
				name : 'notBeforeClientTotalGross'
			},
			{
				name : 'minPersonInvoiceAmt'
			},
			{
				name : 'capPersonInvoiceAmt'
			},
			{
				name : 'minPersonDayInvoiceAmt'
			},
			{
				name : 'capPersonDayInvoiceAmt'
			},
			{
				name : 'minPersonPeriodInvoiceAmt'
			},
			{
				name : 'capPersonPeriodInvoiceAmt'
			},
			{
				name : 'minInvoiceAmt'
			},
			{
				name : 'capTotalInvoiceAmt'
			},
			{
				name : 'status'
			},
			{
				name : 'employeeType'
			},
			{
				name : 'isCalcFlatPercent'
			},
			{
				name : 'idUnionLocal'
			},
			{
				name : 'idContract'
			},
			{
				name : 'notBeforePayDateCol'
			},
			{
				name : 'isAllowForBatch'
			},
			{
				name : 'isGlBreakdown'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			} ]

});