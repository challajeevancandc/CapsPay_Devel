/**
 * Timecard - fringe model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.timecard.Fringe', {
	extend : 'Ext.data.Model',
	idProperty : 'timecardFringeId',
	fields : [{
		name : 'timecardFringeId',
		type : 'int'
	}, {
		name : 'fringeLineId',
		type : 'int'
	}, {
		name : 'timecardHeaderId',
		type : 'int'
	}, {
		name : 'timecardDayId',
		type : 'int'
	}, {
		name : 'scheduleOccupationId',
		type : 'int'
	}, {
		name : 'multiplierCode',
		type : 'string'
	}, {
		name : 'clientProdJobNumId',
		type : 'int'
	}, {
		name : 'tk1ValueFringe',
		type : 'string'
	}, {
		name : 'tk1Value',
		type : 'string'
	}, {
		name : 'tk2Value',
		type : 'string'
	}, {
		name : 'tk3Value',
		type : 'string'
	}, {
		name : 'tk4Value',
		type : 'string'
	}, {
		name : 'tk5Value',
		type : 'string'
	}, {
		name : 'tk6Value',
		type : 'string'
	}, {
		name : 'tk7Value',
		type : 'string'
	}, {
		name : 'tk8Value',
		type : 'string'
	}, {
		name : 'tk9Value',
		type : 'string'
	}, {
		name : 'tk10Value',
		type : 'string'
	}, {
		name : 'isPayoutPending',
		type : 'int'
	}, {
		name : 'fringeEffectiveDate',
		type : 'string'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'string'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'fringeDescription',
		type : 'string'
	}, {
		name : 'fringeDescription2',
		type : 'string'
	}, {
		name : 'fringeRate',
		type : 'float'
	}, {
		name : 'calculatedBy',
		type : 'string'
	}, {
		name : 'fringeQuantity',
		type : 'float'
	}, {
		name : 'fringeAmount',
		type : 'float'
	}]
});