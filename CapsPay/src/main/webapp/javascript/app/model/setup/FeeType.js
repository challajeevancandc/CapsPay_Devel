/**
 * Admin's setup - FeeType model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.FeeType', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'feeType',
				type : 'int'
			},
			{
				name : 'description',
				type : 'int'
			},
			{
				name : 'acctId',
				type : 'int'
			},
			{
				name : 'acctCode',
				type : 'string'
			},
			{
				name : 'glAcctId',
				type : 'int'
			},
			{
				name : 'isGlBreakdown',
				type : 'int'
			},
			{
				name : 'rate',
				type : 'float'
			},
			{
				name : 'rateType',
				type : 'string'
			},
			{
				name : 'employeeType',
				type : 'string'
			},
			{
				name : 'idOverheadType',
				type : 'int'
			},
			{
				name : 'idOverheadTypeCc',
				type : 'int'
			},
			{
				name : 'idOverheadTypeUf',
				type : 'int'
			},
			{
				name : 'idUnionLocal',
				type : 'int'
			},
			{
				name : 'idContract',
				type : 'int'
			},
			{
				name : 'isCalcTaxableGross',
				type : 'int'
			},
			{
				name : 'isCalcNonTaxGross',
				type : 'int'
			},
			{
				name : 'isCalcTaxableExpenses',
				type : 'int'
			},
			{
				name : 'isCalcNonTaxExpenses',
				type : 'int'
			},
			{
				name : 'isCalcTaxes',
				type : 'int'
			},
			{
				name : 'isCalcUnion',
				type : 'int'
			},
			{
				name : 'isCalcWc',
				type : 'int'
			},
			{
				name : 'isBasedOnWc',
				type : 'int'
			},
			{
				name : 'isLocal',
				type : 'int'
			},
			{
				name : 'isState',
				type : 'int'
			},
			{
				name : 'notBeforeClientPayrollWeeks',
				type : 'int'
			},
			{
				name : 'notBeforeClientTotalGross',
				type : 'int'
			},
			{
				name : 'minPersonInvoiceAmt',
				type : 'float'
			},
			{
				name : 'capPersonInvoiceAmt',
				type : 'float'
			},
			{
				name : 'minPersonDayInvoiceAmt',
				type : 'float'
			},
			{
				name : 'capPersonDayInvoiceAmt',
				type : 'float'
			},
			{
				name : 'minPersonPeriodInvoiceAmt',
				type : 'float'
			},
			{
				name : 'capPersonPeriodInvoiceAmt',
				type : 'float'
			},
			{
				name : 'minInvoiceAmt',
				type : 'float'
			},
			{
				name : 'capTotalInvoiceAmt',
				type : 'float'
			},
			{
				name : 'status',
				type : 'string'
			},
			{
				name : 'isCalcFlatPercent',
				type : 'int'
			},
			{
				name : 'notBeforePayDateCol',
				type : 'date'
			},
			{
				name : 'isAllowForBatch',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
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