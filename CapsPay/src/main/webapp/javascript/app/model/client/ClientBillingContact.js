/**
 * Client - Client Billing Contact model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientBillingContact', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'type',
				type : 'string'
			},
			{
				name : 'idClient',
				type : 'int'
			},
			{
				name : 'clientName',
				type : 'string'
			},
			{
				name : 'amCustomerNum',
				type : 'string'
			},
			{
				name : 'contactDear',
				type : 'string'
			},
			{
				name : 'contactFirst',
				type : 'string'
			},
			{
				name : 'contactLast',
				type : 'string'
			},
			{
				name : 'address1',
				type : 'string'
			},
			{
				name : 'address2',
				type : 'string'
			},
			{
				name : 'addressType',
				type : 'string'
			},
			{
				name : 'city',
				type : 'string'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'zip',
				type : 'string'
			},
			{
				name : 'iso',
				type : 'string'
			},
			{
				name : 'phone1',
				type : 'string'
			},
			{
				name : 'phone2',
				type : 'string'
			},
			{
				name : 'fax',
				type : 'string'
			},
			{
				name : 'email',
				type : 'string'
			},
			{
				name : 'deleted',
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
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});