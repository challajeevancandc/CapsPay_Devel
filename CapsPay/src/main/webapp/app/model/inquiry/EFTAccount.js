/**
 * inquiry - Eft Account info model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.inquiry.EFTAccount', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'accountNumber',
				type : 'string'
			},
			{
				name : 'routingNumber',
				type : 'string'
			},
			{
				name : 'accountType',
				type : 'string'
			},
			{
				name : 'eftAmount',
				type : 'float'
			}
			]

});