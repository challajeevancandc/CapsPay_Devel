/**
 * inquiry - State tax model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.inquiry.StateTax', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'state'
			},
			{
				name : 'sutaTaxable'
			},
			{
				name : 'sutaEr'
			},
			{
				name : 'stateTaxable'
			},
			{
				name : 'stateWh'
			},
			{
				name : 'sdiTaxable'
			},
			{
				name : 'sdiWh'
			}]

});