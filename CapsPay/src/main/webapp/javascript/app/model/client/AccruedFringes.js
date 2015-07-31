/**
 * Client - AccruedFringes model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.AccruedFringes', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idProject'
			},
			{
				name : 'idClient'
			},
			{
				name : 'clientName'
			},
			{
				name : 'projName'
			},
			{
				name : 'fringeType'
			},
			{
				name : 'idBatch'
			},
			{
				name : 'fringeAmount'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'employeeName',
				type : 'string',
				convert : function(v, record) {
					return record.get('firstName') + ', '
							+ record.get('lastName')
				}
			}]

});