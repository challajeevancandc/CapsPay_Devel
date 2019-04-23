/**
 * Sick Time Zip Codes Rules model
 * 
 */

Ext.define('CapsPay.model.rules.SickTimeZipCodes', {
	extend : 'Ext.data.Model',
	idProperty : 'sickTimeZipCodeId',
	fields : [{
		name : 'sickTimeZipCodeId',
		type : 'int'
	}, {
		name : 'sickTimeAccrualRuleId',
		type : 'int'
	}, {
		name : 'zipCodeFrom',
		type : 'string'
	}, {
		name : 'zipCodeTo',
		type : 'string'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'sickRuleName',
		type : 'string'
	},{
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}]
});