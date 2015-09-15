/**
 * NightPremiumDetail model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.NightPremiumDetail', {
	extend : 'Ext.data.Model',
	idProperty : 'nightPremiumDetailId',
	fields : [
			{
				name : 'nightPremiumDetailId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'nightPremiumId',
				type : 'int'
			},
			{
				name : 'calledToWorkBegin',
				type : 'float'
			},
			{
				name : 'calledToWorkEnd',
				type : 'float'
			},
			{
				name : 'workDayStartBegin',
				type : 'float'
			},
			{
				name : 'workDayStartEnd',
				type : 'float'
			},
			{
				name : 'premiumPercentage',
				type : 'float'
			},
			{
				name : 'payOn1xOnly',
				type : 'int'
			},
			{
				name : 'payAt1xOnly',
				type : 'int'
			},
			{
				name : 'payWorkedOnly',
				type : 'int'
			},
			{
				name : 'payOnGoldTime',
				type : 'int'
			},
			{
				name : 'maximumHourlyRate',
				type : 'float'
			},
			{
				name : 'includeTravelAM',
				type : 'int'
			},
			{
				name : 'includeTravelPM',
				type : 'int'
			},
			{
				name : 'includeMakeupAM',
				type : 'int'
			},
			{
				name : 'includeMakeupPM',
				type : 'int'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper
							.getDefaultDateFormat());
				}
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});