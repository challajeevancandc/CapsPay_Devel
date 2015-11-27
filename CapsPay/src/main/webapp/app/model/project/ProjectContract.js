/**
 * Project- Project Contract model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.ProjectContract', {
	extend : 'Ext.data.Model',
	idProperty : 'projectContractId',
	fields : [
			{
				name : 'projectContractId',
				type : 'int'
			},
			{
				name : 'contractName',
				type : 'string'
			},
			{
				name : 'contractType',
				type : 'string'
			},
			{
				name : 'contractId',
				type : 'int'
			},
			{
				name : 'projectId',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'int'
			}, {
				name : 'userId',
				type : 'string'
			}]
});