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
				name : 'sutaTaxableGross',
				type : 'float'
			},
			{
				name : 'sutaWh',
				type : 'float'
			},
			{
				name : 'stateTaxableGross',
				type : 'float'
			},
			{
				name : 'stateWh',
				type : 'float'
			},
			{
				name : 'stateSDIGross',
				type : 'float'
			},
			{
				name : 'stateSDIWh',
				type : 'float'
			},
			{
				name : 'stateOtherTaxableGross',
				type : 'float'
			},
			{
				name : 'stateOtherWh',
				type : 'float'
			}]

});