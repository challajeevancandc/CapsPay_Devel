/**
 * This is Wc Mapping model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.WcMapping', {
	extend : 'Ext.data.Model',
	idProperty : 'workersCompenastionMappingId',
	fields : [
			{
				name : 'workersCompenastionMappingId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'workersCompensationId',
				type : 'int'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'workersCompensationCode',
				type : 'string'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'userId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}

	]
});