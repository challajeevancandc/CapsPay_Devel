/**
 * Eor model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.Eor', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'corpCode'
			},
			{
				name : 'corpName'
			},
			{
				name : 'dbaName'
			},
			{
				name : 'fedId'
			},
			{
				name : 'address1'
			},
			{
				name : 'address2'
			},
			{
				name : 'city'
			},
			{
				name : 'state'
			},
			{
				name : 'zip'
			},
			{
				name : 'iso'
			},
			{
				name : 'maxPmtAmt'
			},
			{
				name : 'logoPath'
			},
			{
				name : 'exportDir'
			},
			{
				name : 'employerNo'
			},
			{
				name : 'accountmateDb'
			},
			{
				name : 'lastInvoiceNum'
			},
			{
				name : 'isActive'
			},
			{
				name : 'masterTaxCode'
			},
			{
				name : 'forceSUIRes'
			},
			{
				name : 'accountmateDb'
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