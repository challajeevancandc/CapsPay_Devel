/**
 * Client - ClientEmployee model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.ClientEmployee', {
	extend : 'Ext.data.Model',
	idProperty : 'clientEmployeeId',
	fields : [{
		name : 'clientEmployeeId',
		type : 'int'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'lastName',
		type : 'string'
	}, {
		name : 'firstName',
		type : 'string'
	}, {
		name : 'sscn',
		type : 'string'
	},
	/*
	 * { name : 'workersCompTypeCode', type : 'string' },
	 */
	{
		name : 'amEmployeeNumber',
		type : 'string'
	}, {
		name : 'email',
		type : 'string'
	}, {
		name : 'sutaState',
		type : 'string'
	}, {
		name : 'isCorpInd',
		type : 'int'
	}, {
		name : 'eorEmployeeId',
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
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'userId',
		type : 'string'
	},
		{
			name: 'maskedSsn',
			type: 'string'
		},
		{
			name: 'tempSsn',
			type: 'string'
		}, {
			name: 'originalSsn',
			type: 'string'
		}, {
			name: 'maskedAmEmployeeNumber',
			type: 'string'
		}, {
			name: 'tempAmEmployeeNumber',
			type: 'string'
		}

		]

});