/**
 * inquiry - Eft Account info model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.inquiry.EFTAccount', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'accountNumber'
			},
			{
				name : 'routingNumber'
			},
			{
				name : 'accountType'
			},
			{
				name : 'eftAccount'
			}
			]

});