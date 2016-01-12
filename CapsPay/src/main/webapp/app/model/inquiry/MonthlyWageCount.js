/**
 * inquiry - MonthlyWageCount model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.inquiry.MonthlyWageCount', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'workState',
				type : 'string'
			},
			{
				name : 'monthToDateGross',
				type : 'int'
			},
			{
				name : 'monthToDateCount',
				type : 'int'
			}]

});