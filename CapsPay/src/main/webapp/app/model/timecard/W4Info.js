/**
 * Timecard - W4Info model
 * 
 * @author Shaun
 */

Ext.define('CapsPay.model.timecard.W4Info', {
	extend : 'Ext.data.Model',
	fields : [// W4 Federal fields
	{
		name : 'currentW4FederalFilingStatus',
		type : 'string'
	}, {
		name : 'currentW4FederalExtraWithholding',
		type : 'float'
	}, {
		name : 'currentW4FederalDependentAmounts',
		type : 'float'
	}, {
		name : 'currentW4FederalOtherIncome',
		type : 'float'
	}, {
		name : 'currentW4FederalDeductions',
		type : 'float'
	}, {
		name : 'w4FederalNumAllowances',
		type : 'int'
	}]
});