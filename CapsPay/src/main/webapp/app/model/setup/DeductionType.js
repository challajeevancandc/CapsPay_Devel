/**
 * Admin's setup - Deduction Type model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.DeductionType', {
	extend : 'Ext.data.Model',
	idProperty : 'deductionTypeId',
	fields : [{
		name : 'deductionTypeId',
		type : 'int'
	}, {
		name : 'deductionClassId',
		type : 'int'
	}, {
		name : 'deductionClass',
		type : 'string'
	}, {
		name : 'deductionType',
		type : 'string'
	}, {
		name : 'description',
		type : 'string'
	}, {
		name : 'shortDescription',
		type : 'string'
	}, {
		name : 'calculateBy',
		type : 'string'
	}, {
		name : 'calculateOn',
		type : 'string'
	}, {
		name : 'calculateRate',
		type : 'float'
	}, {
		name : 'payableAccount', // glAccount
		type : 'string'
	}, {
		name : 'glDebitAccount',
		type : 'string'
	}, {
		name : 'glCreditAccount',
		type : 'string'
	}, {
		name : 'capLifeTimeAmount',
		type : 'float'
	}, {
		name : 'capYtdAmount',
		type : 'float'
	}, {
		name : 'capWorkPeriodAmount',
		type : 'float'
	}, {
		name : 'capMonthAmount',
		type : 'float'
	}, {
		name : 'capCheckAmount',
		type : 'float'
	}, {
		name : 'isUnionDeduction',
		type : 'int'
	}, {
		name : 'isAllowForBatch',
		type : 'int'
	}, {
		name : 'isAllowForTc',
		type : 'int'
	}, {
		name : 'isBillableDeduction',
		type : 'int'
	}, {
		name : 'isDgaEmployeePension',
		type : 'int'
	}, {
		name : 'isSendToAP',
		type : 'int'
	},{
		name : 'isAgentFee',
		type : 'int'
	},{
		name : 'is401kDeduction',
		type : 'int'
    }, {
        name: 'is401CatchUpEligible',
        type: 'int'
    }, {
		name : 'symmetryTaxId',
		type : 'int'
	},{
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'createDatetime',
		type : 'date'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
        name : 'isActive',
        type : 'int'
    }]
});