/**
 * Client Sick Time Accrual Rules model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.ClientSickTimeAccrualRules', {
	extend : 'Ext.data.Model',
	idProperty : 'clientSickTimeAccrualRuleId',
	fields : [{
		name : 'clientSickTimeAccrualRuleId',
		type : 'int'
	},{
		name : 'sickTimeAccrualRuleId',
		type : 'int'
	},{
		name : 'clientId',
		type : 'int'
	}, {
		name : 'ruleName',
		type : 'string'
	}, {
		name : 'maximumAccrualPerYear',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}]
});