/**
 * rules client Sick Time pool model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.ClientSickTimePool', {
	extend : 'Ext.data.Model',
	idProperty : 'clientSickTimePoolId',
	fields : [{
		name : 'clientSickTimePoolId',
		type : 'int'
	}, {
		name : 'poolName',
		type : 'string'
	}, {
		name : 'description',
		type : 'string'
	}, {
		name : 'isActive',
		type : 'int'
	}, {
		name : 'eorId',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}]
});