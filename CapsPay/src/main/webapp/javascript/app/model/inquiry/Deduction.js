/**
 * inquiry - Deductions tax model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.inquiry.Deduction', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'deductionCode'
			},
			{
				name : 'shortDesc'
			},
			{
				name : 'type'
			},
			{
				name : 'amtPctRate'
			},
			{
				name : 'total'
			},
			{
				name : 'minYtdGross'
			},
			{
				name : 'maxYtdGross'
			},
			{
				name : 'deductionLimit'
			},
			{
				name : 'maxCheckDeduction'
			},
			{
				name : 'vendorNumber'
			}
			]

});