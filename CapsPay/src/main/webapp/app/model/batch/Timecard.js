/**
 * Batch - Timecard model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.batch.Timecard', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'idPayCard'  
	}, {
		name : 'idBatch'  
	}, {
		name : 'idProjectEmployee'
	}, {
		name : 'idOccupation'
	}, {
		name : 'idTimecardHeader'
	}, {
		name : 'idEorEmployee'
	}, {
		name : 'updateCount'
	}, {
		name : 'lastName'
	}, {
		name : 'firstName'
	}, {
		name : 'eid'
	}, {
		name : 'payFreq'
	}, {
		name : 'workPeriod'
	}, {
		name : 'startOfWeek'
	}, {
		name : 'occCode'
	}, {
		name : 'jobTitle'
	}, {
		name : 'totalGross'
	}, {
		name : 'estimatedGross'
	}, {
		name : 'timecardType'
	}, {
		name : 'notes'
	}, {
		name : 'checkMemo'
	}, {
		name : 'prevTimecardType'
	}, {
		name : 'adjustedFrom'
	}, {
		name : 'adjustedTo'
	}, {
		name : 'adjustment'
	}, {
		name : 'voidType'
	}
	]

});