/**
 * Eor-Tax Payment model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.TaxPayment', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'taxType',
				type : 'string'
			},
			{
				name : 'masterTaxCode',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'fromPayYearMonth',
				type : 'int'
			},
			{
				name : 'toPayYearMonth',
				type : 'int'
			},
			{
				name : 'calculatedOn',
				type : 'int'
			},
			{
				name : 'taxWithheld',
				type : 'int'
			},
			{
				name : 'taxPaid',
				type : 'int'
			},
			{
				name : 'taxToPay',
				type : 'int'
			} ]
});