/**
 * Timecard - fringe model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.batch.timecard.Fringe', {
	extend : 'Ext.data.Model',
	idProperty : 'timecardFringeId',
	fields : [ {
		name : 'timecardFringeId',
		type : 'int'
	}, {
		name : 'fringeDescription'  ,
		type : 'string'
	}, {
		name : 'fringeDescription2' ,
		type : 'string'
	}, {
		name : 'fringeRate',
		type : 'float'
	},  {
		name : 'calculatedBy',
		type : 'string'
	},{
		name : 'fringeQuantity',
		type : 'float'
	},{
		name : 'fringeAmount',
		type : 'float'
	}
	]
});