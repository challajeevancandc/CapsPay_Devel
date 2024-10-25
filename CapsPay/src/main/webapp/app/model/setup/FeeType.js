/**
 * Admin's setup - FeeType model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.FeeType', {
	extend : 'Ext.data.Model',
	idProperty : 'feeTypeId',
	fields : [{
		name : 'feeTypeId',
		type : 'int'
	}, {
		name : 'feeType',
		type : 'string'
	}, {
		name : 'description',
		type : 'string'
	}, {
		name : 'accountId', // accountCode
		type : 'int'
	}, {
		name : 'glAccount',
		type : 'string'
	}, {
		name : 'isGlBreakdown',
		type : 'int'
	}, {
		name : 'rate',
		type : 'float'
	}, {
		name : 'rateType',
		type : 'string'
	}, {
		name : 'employeeType',
		type : 'string'
	}, {
		name : 'overheadTypeId',
		type : 'int'
	}, {
		name : 'costCodeOverheadTypeId',
		type : 'int'
	}, {
		name : 'uploadFilesOverheadTypeId',
		type : 'int'
	}, {
		name : 'overheadType',
		type : 'string'
	}, {
		name : 'costCodeOverheadType',
		type : 'string'
	}, {
		name : 'uploadFilesOverheadType',
		type : 'string'
	}, {
		name : 'contractId',
		type : 'int'
	}, {
		name : 'unionLocalId',
		type : 'int'
	}, {
		name : 'isBasedOnWorkersCompensationType',
		type : 'int'
	}, {
		name : 'isExcludeWorkersCompensationType',
		type : 'int'
	}, {
		name : 'isReplaceBillingTaxes',
		type : 'int'
	}, {
		name : 'isBasedOnLocation',
		type : 'int'
	}, {
		name : 'isCalculateOnTaxableGross',
		type : 'int'
	}, {
		name : 'isCalculateOnNonTaxableGross',
		type : 'int'
	}, {
		name : 'isCalculateOnTaxableExpenses',
		type : 'int'
	}, {
		name : 'isCalculateOnNonTaxableExpenses',
		type : 'int'
	}, {
		name : 'isCalculateOnFringes',
		type : 'int'
	}, {
		name : 'isCalculateOnWorkersCompensation',
		type : 'int'
	}, {
		name : 'isCalculateOnTaxes',
		type : 'int'
	}, {
		name : 'isCalculateOnInvoiceTotal',
		type : 'int'
	}, {
		name : 'isAllowForBatch',
		type : 'int'
	}, {
		name : 'status',
		type : 'string'
	}, {
		name : 'notBeforeClientTotalGross',
		type : 'float'
	}, {
		name : 'notBeforeClientPayrollWeeks',
		type : 'int'
	}, {
		name : 'notBeforePayDate',
		type : 'string'
	}, {
		name : 'minInvoiceAmount',
		type : 'float'
	}, {
		name : 'minPersonInvoiceAmount',
		type : 'float'
	}, {
		name : 'capPersonInvoiceAmount',
		type : 'float'
	}, {
		name : 'minPersonDayInvoiceAmount',
		type : 'float'
	}, {
		name : 'capPersonDayInvoiceAmount',
		type : 'float'
	}, {
		name : 'minPersonPeriodInvoiceAmount',
		type : 'float'
	}, {
		name : 'capPersonPeriodInvoiceAmount',
		type : 'float'
	}, {
		name : 'capTotalInvoiceAmount',
		type : 'float'
	}, {
		name : 'capPersonYTDAmount',
		type : 'float'
	}, {
		name : 'debitGLAccountId',
		type : 'int'
	}, {
		name : 'creditGLAccountId',
		type : 'int'
	}, {
		name : 'capsSWRate',
		type : 'float'
	}, {
		name : 'paiSWRate',
		type : 'float'
	}, {
		name : 'createDatetime',
		type : 'date'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'rebateDebitGLAccountId',
		type : 'int'
	}, {
		name : 'rebateCreditGLAccountId',
		type : 'int'
		}, {
		name : 'isTechFee',
		type : 'int'
	}, {
		name : 'techFeeRate',
		type : 'float'
	
	}, {
		name : 'isSendToAP',
		type : 'int'
	},{
		name : 'isSendToAR',
		type : 'int'
	}]
});