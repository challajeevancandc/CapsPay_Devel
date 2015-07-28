/**
 * Project- Project Contract model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.ProjectContract', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'coontractName'
			},
			{
				name : 'contractType'
			},
			{
				name : 'idcontract'
			},
			{
				name : 'idproject'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount'
			}, {
				name : 'updateUser'
			} ]
});