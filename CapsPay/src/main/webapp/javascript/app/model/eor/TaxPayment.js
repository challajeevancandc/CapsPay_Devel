/**
 * Eor-Tax Payment model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.TaxPayment', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'state'
			},
			{
				name : 'taxType'
			},
			{
				name : 'masterTaxCode'
			},
			{
				name : 'description'
			},
			{
				name : 'fromPayYearMonth'
			},
			{
				name : 'toPayYearMonth'
			},
			{
				name : 'calculatedOn'
			},
			{
				name : 'taxWithheld'
			},
			{
				name : 'taxPaid'
			},
			{
				name : 'taxToPay'
			} ]
});