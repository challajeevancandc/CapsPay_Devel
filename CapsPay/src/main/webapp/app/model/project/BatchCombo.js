/**
 * project - Batches model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.BatchCombo', {
	extend : 'Ext.data.Model',
	idProperty : 'batchId',
	fields : [
			{
				name : 'batchId' ,// idbatch //BatchNum
				type : 'int'
			},
			{
				name : 'projectId',
				type : 'int'
			},
			{
				name : 'batchType',
				type : 'string'
			},
			{
				name : 'batchDescription',
				type : 'string'
			},
			{
				name : 'batchStatus',
				type : 'string'
			},
			{
				name : 'eorId' ,
				type : 'int'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'clientName',
				type : 'string'
			}]

});