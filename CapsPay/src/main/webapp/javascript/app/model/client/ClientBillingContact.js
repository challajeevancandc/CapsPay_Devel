/**
 * Client - Client Billing Contact model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientBillingContact', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'type'
			},
			{
				name : 'idClient'
			},
			{
				name : 'clientName'
			},
			{
				name : 'amCustomerNum'
			},
			{
				name : 'contactDear'
			},
			{
				name : 'contactFirst'
			},
			{
				name : 'contactLast'
			},
			{
				name : 'address1'
			},
			{
				name : 'address2'
			},
			{
				name : 'addressType'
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
				name : 'phone1'
			},
			{
				name : 'phone2'
			},
			{
				name : 'fax'
			},
			{
				name : 'email'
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