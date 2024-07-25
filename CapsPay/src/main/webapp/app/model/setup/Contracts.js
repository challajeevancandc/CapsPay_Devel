/**
 * setup contracts model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.Contracts', {
	extend : 'Ext.data.Model',
	idProperty : 'contractId',
	fields : [{
		name : 'contractId',
		type : 'int'
	}, {
		name : 'contractName',
		type : 'string'
	}, {
		name : 'description',
		type : 'string'
	}, {
		name : 'contractTypeId',
		type : 'int'
	}, {
		name : 'contractType',
		type : 'string',
		convert : function(v, record) {
			if (record.data.contractType != undefined && record.data.contractType != null)
				return Ext.util.Format.uppercase(record.data.contractType);
		}
	}, {
		name : 'timeRoundingDayMins',
		type : 'int'
	}, {
		name : 'timeRoundingPunchMins',
		type : 'int'
	}, {
		name : 'amContractType',
		type : 'string'
	}, {
		name : 'goldTimeSupported',
		type : 'int'
	}, {
		name : 'travelHoursMin',
		type : 'float'
	}, {
		name : 'travelHoursMax',
		type : 'float'
	}, {
		name : 'otRoundingMins',
		type : 'int'
	}, {
		name : 'isPrevWeekConsecDays',
		type : 'int'
	}, {
		name : 'isSundayIsDay7',
		type : 'int'
	}, {
		name : 'isCalcFringes',
		type : 'int'
	}, {
		name : 'isDoesNotRequireHireLocations',
		type : 'int'
	}, {
		name : 'isSameBumpOnPremiumDays',
		type : 'int'
	}, {
		name : 'isNdbAllowed',
		type : 'int'
	}, {
		name : 'isForcePremOtBased10',
		type : 'int'
	}, {
		name : 'isHideDriveTime',
		type : 'int'
	}, {
		name : 'isHalfDayAllowed',
		type : 'int'
	}, {
		name : 'isNonUnion',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'fromContractId',
		type : 'int'
	}, {
		name : 'isCopyContract',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'isSickTimeAccrual',
		type : 'int'
	}, {
		name : 'isActive',
		type : 'int'
	}, {
		name : 'isApplyProducersWeek',
		type : 'int'
	}, {
		name : 'isDisplayEmployerContributions',
		type : 'int'
	}, {
		name : 'isHideUnpaidTravel',
		type : 'int'
	}, {
		name : 'scaleNotes',
		type : 'string'
	}, {
		name : 'ruleNotes',
		type : 'string'
	}, {
		name : 'fringeNotes',
		type : 'string'
	}, {
		name : 'contractExpirationDate',
		type : 'string'
	}, {
		name : 'isScaleWarning',
		type : 'int'
	},{
		name : 'isHideSickLeaveOnCheckStub',
		type : 'int'
	}]
});