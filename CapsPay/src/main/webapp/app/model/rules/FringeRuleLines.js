/**
 * Fringe Rule Lines model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.FringeRuleLines', {
	extend : 'Ext.data.Model',
	idProperty : 'fringeLineId',
	fields : [{
		name : 'fringeLineId',
		type : 'int'
	}, {
		name : 'fringeRuleId',
		type : 'int'
	}, {
		name : 'fringeTypeId',
		type : 'int'
	}, {
		name : 'overheadType',
		type : 'string'
	}, {
		name : 'payToEmployee',
		type : 'int'
	}, {
		name : 'billToClient',
		type : 'int'
	}, {
		name : 'sentToAm',
		type : 'int'
	}, {
		name : 'payTypeCode',
		type : 'string'
	}, {
		name : 'includeMp',
		type : 'int'
	}, {
		name : 'includeNp',
		type : 'int'
	}, {
		name : 'includeLd',
		type : 'int'
	}, {
		name : 'includeRv',
		type : 'int'
	}, {
		name : 'includePf',
		type : 'int'
	}, {
		name : 'includeGross',
		type : 'int'
	}, {
		name : 'includeHoliday',
		type : 'int'
	}, {
		name : 'includeVacation',
		type : 'int'
	}, {
		name : 'includeTravelday',
		type : 'int'
	}, {
		name : 'includeIdleDay',
		type : 'int'
	}, {
		name : 'includeExpense',
		type : 'int'
	}, {
		name : 'isIncludePensionGross',
		type : 'int'
	}, {
		name : 'isIncludePensionUnits',
		type : 'int'
	}, {
		name : 'isTrainingTrust',
		type : 'int'
	}, {
		name : 'fringeType',
		type : 'string'
	}, {
		name : 'fringeSubType',
		type : 'string'
	}, 
	{
		name : 'is401k',
		type : 'int'
	},
	{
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
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	},

	{
		name : 'fringeLineDetailId',
		type : 'int'
	}, {
		name : 'amount',
		type : 'float'
	}, {
		name : 'multiplierCode',
		type : 'string'
	}, {
		name : 'roundingCode',
		type : 'string'
	}, {
		name : 'erMatchMaxPercent',
		type : 'float'
	},{
		name : 'minimumUnits',
		type : 'float'
	}, {
		name : 'maximumUnits',
		type : 'float'
	}, {
		name : 'minimunUnitsDaily',
		type : 'float'
	}, {
		name : 'maximumUnitsDaily',
		type : 'float'
	}, {
		name : 'capDaily',
		type : 'float'
	}, {
		name : 'capEpisode',
		type : 'float'
	}, {
		name : 'capProject',
		type : 'float'
	}, {
		name : 'capAnnual',
		type : 'float'
	}, {
		name : 'capAnnualPerClient',
		type : 'float'
	}, {
		name : 'inUse',
		type : 'int'
	}, {
		name : 'minAmtDaily',
		type : 'float'
	}, {
		name : 'isHNWDoNotCalculate',
		type : 'int'
	}, {
		name : 'maxUnitsPerWeek',
		type : 'float'
	}, {
		name : 'isInfoOnly',
		type : 'int'
	},{
		name : 'isShowOnCheckStub',
		type : 'int'
	}, {
		name : 'fullShiftInHoursFrom',
		type : 'int'
	}, {
		name : 'fullShiftInHoursUpto',
		type : 'int'
	}, {
		name : 'partialShiftInHoursFrom',
		type : 'int'
	}, {
		name : 'partialShiftInHoursUpto',
		type : 'int'
	},{
		name : 'isShift',
		type : 'int'
	}]
});