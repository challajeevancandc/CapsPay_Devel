/**
 * This is Work Zone model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.WorkZone', {
	extend : 'Ext.data.Model',
	idProperty : 'workZoneId',
	fields : [
			{
				name : 'workZoneId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'contractType',
				type : 'string'
			},
			{
				name : 'unionLocalId',
				type : 'int'
			},
			{
				name : 'contractTypeId',
				type : 'int'
			},
			{
				name : 'workZone',
				type : 'string'
			},
			{
				name : 'workZoneDescription',
				type : 'string'
			},
			{
				name : 'workZoneOrder',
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
			} ]
});