/**
 * Timecard - Details model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.timecard.Detail', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'date',
		type : 'string'
	}, {
		name : 'hours',
		type : 'string'
	}, {
		name : 'multiplier',
		type : 'string'
	}, {
		name : 'hourlyPayRate',
		type : 'float'
	}, {
		name : 'payTypeCode',
		type : 'string'
	}, {
		name : 'costCode',
		type : 'string'
	}, {
		name : 'gross',
		type : 'float'
	}, {
		name : 'workState',
		type : 'string'
	}, {
		name : 'jobTitle',
		type : 'string'
	}, {
		name : 'sortOrder',
		type : 'int'
	}, {
		name : 'isColor',
		type : 'int'
	} ]
});