/**
 * Admin's setup - FeeType model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.FeeType', {
	extend : 'Ext.data.Model',
	idProperty : 'feeTypeId',
	fields : [
			{
				name : 'feeTypeId',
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
				name : 'accountId',
				type : 'int'
			},
			{
				name : 'accounttCode',
				type : 'string'
			},
			{
				name : 'glAccounttId',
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
				name : 'overheadTypeId',
				type : 'int'
			},
			{
				name : 'costCodeOverheadTypeId',
				type : 'int'
			},
			{
				name : 'uploadFilesOverheadTypeId',
				type : 'int'
			},
			{
				name : 'unionLocalId',
				type : 'int'
			},
			{
				name : 'contractId',
				type : 'int'
			},
			{
				name : 'isCalculateOnTaxableGross',
				type : 'int'
			},
			{
				name : 'isCalculateOnNonTaxGross',
				type : 'int'
			},
			{
				name : 'isCalculateOnTaxableExpenses',
				type : 'int'
			},
			{
				name : 'isCalculateOnNonTaxExpenses',
				type : 'int'
			},
			{
				name : 'isCalculateOnTaxes',
				type : 'int'
			},
			{
				name : 'isCalculateOnUnion',
				type : 'int'
			},
			{
				name : 'isCalculateOnInvoiceTotal',
				type : 'int'
			},
			{
				name : 'isCalculateOnFringes',
				type : 'int'
			},
			{
				name : 'isCalculateOnWorkersCompensation',
				type : 'int'
			},
			{
				name : 'isBasedOnWorkersCompensationType',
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
				name : 'minPersonInvoiceAmount',
				type : 'float'
			},
			{
				name : 'capPersonInvoiceAmount',
				type : 'float'
			},
			{
				name : 'minPersonDayInvoiceAmount',
				type : 'float'
			},
			{
				name : 'capPersonDayInvoiceAmount',
				type : 'float'
			},
			{
				name : 'minPersonPeriodInvoiceAmount',
				type : 'float'
			},
			{
				name : 'capPersonPeriodInvoiceAmount',
				type : 'float'
			},
			{
				name : 'minInvoiceAmount',
				type : 'float'
			},
			{
				name : 'capTotalInvoiceAmount',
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
				name : 'notBeforePayDate',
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
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});