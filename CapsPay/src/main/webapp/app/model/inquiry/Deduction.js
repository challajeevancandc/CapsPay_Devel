/**
 * inquiry - Deductions tax model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.inquiry.Deduction', {
	extend : 'Ext.data.Model',
	fields : [
		/*	{
				name : 'id'
			},*/
			{
				name : 'deductionCode',
				type : 'string'
			},
			{
				name : 'shortDescription',
				type : 'string'
			},
			{
				name : 'type',
				type : 'string'
			},
			{
				name : 'amount',
				type : 'float'
			},
			{
				name : 'total',
				type : 'float'
			},
			{
				name : 'minimumYtdGross',
				type : 'float'
			},
			{
				name : 'maximumYtdGross',
				type : 'float'
			},
			{
				name : 'deductionLimit',
				type : 'float'
			},
			{
				name : 'maximumCheckDeduction',
				type : 'float'
			},
			{
				name : 'vendorNumber',
				type : 'string'
			}
			]

});