/**
 * This is Holiday Definition model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.HolidayDefinition', {
	extend : 'Ext.data.Model',
	idProperty : 'holidayDefinitionId',
	fields : [
			{
				name : 'holidayDefinitionId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'holidayCode',
				type : 'string'
			},
			{
				name : 'holidayName',
				type : 'string'
			},
			{
				name : 'holidayOrder',
				type : 'string'
			},
			{
				name : 'holidayGroup',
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