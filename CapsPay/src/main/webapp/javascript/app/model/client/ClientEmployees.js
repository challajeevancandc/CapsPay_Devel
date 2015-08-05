/**
 * Client - ClientEmployees model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.ClientEmployees', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idclient'
			},
			{
				name : 'lastName'
			},
			{
				name : 'firstName'
			},
			{
				name : 'ssn'
			},
			{
				name : 'wcompTypeCode'
			},
			{
				name : 'amEmployeeNum'
			},
			{
				name : 'email'
			},
			{
				name : 'sutaState'
			},
			{
				name : 'isCorpInd'
			},
			{
				name : 'ideorEmployee'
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
			}]

});