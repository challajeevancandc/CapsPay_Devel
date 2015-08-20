/**
 * This is Work Zone model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.WorkZone', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'contractType',
				type : 'string'
			},
			{
				name : 'idunionlocal',
				type : 'int'
			},
			{
				name : 'workZone',
				type : 'string'
			},
			{
				name : 'workZoneDesc',
				type : 'string'
			},
			{
				name : 'workZoneOrder',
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
			} ]
});