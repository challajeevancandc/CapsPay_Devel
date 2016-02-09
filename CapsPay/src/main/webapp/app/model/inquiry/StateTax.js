/**
 * inquiry - State tax model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.inquiry.StateTax', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'sutaTaxable',
				type : 'float'
			},
			{
				name : 'sutaEr',
				type : 'float'
			},
			{
				name : 'stateTaxable',
				type : 'float'
			},
			{
				name : 'stateWh',
				type : 'float'
			},
			{
				name : 'sdiTaxable',
				type : 'float'
			},
			{
				name : 'sdiWh',
				type : 'float'
			},
			{
				name : 'otherTaxable',
				type : 'float'
			},
			{
				name : 'otherWh',
				type : 'float'
			}]

});