/**
 * inquiry - Local tax model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.inquiry.LocalTax', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'localCode'
			},
			{
				name : 'localTaxable'
			},
			{
				name : 'localWh'
			}]

});