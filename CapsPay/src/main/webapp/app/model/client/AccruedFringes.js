/**
 * Client - AccruedFringes model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.AccruedFringes', {
	extend : 'Ext.data.Model',
	idProperty : 'accruedFringeId',
	fields : [
			{
				name : 'accruedFringeId',
				type : 'int'
			},
			{
				name : 'fringeTypeId',
				type : 'int'
			},
			{
				name : 'eorId',
				type : 'int'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'clientName',
				type : 'string'
			},
			{
				name : 'projectName',
				type : 'string'
			},
			{
				name : 'fringeType',
				type : 'string'
			},
			{
				name : 'batchId',
				type : 'int'
			},
			{
				name : 'fringeAmount',
				type : 'float'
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
			},
			{
				name : 'employeeName',
				type : 'string',
				convert : function(v, record) {
					return record.get('firstName') + ', '+ record.get('lastName');
				}
			}]

});