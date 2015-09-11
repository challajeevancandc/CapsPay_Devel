/**
 * This is Work Status model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.WorkStatus', {
	extend : 'Ext.data.Model',
	idProperty : 'workStatusId',
	fields : [
			{
				name : 'workStatusId',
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
				name : 'workStatus',
				type : 'string'
			},
			{
				name : 'workStatusDesc',
				type : 'string'
			},
			{
				name : 'workStatusOrder',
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
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]
});