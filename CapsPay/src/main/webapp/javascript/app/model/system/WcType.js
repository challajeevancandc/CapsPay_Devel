/**
 * This is WcType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.WcType', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'workersCompensationId',
				type : 'int'
			},
			{
				name : 'workersCompensationDefinitionId',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'contractType',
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}
	]
});