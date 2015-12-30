/**
 * This is WcType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.WcType', {
	extend : 'Ext.data.Model',
	idProperty : 'workersCompensationId',
	fields : [
			{
				name : 'workersCompensationId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'workersCompensationType',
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
				name : 'contractTypeId',
				type : 'int'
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