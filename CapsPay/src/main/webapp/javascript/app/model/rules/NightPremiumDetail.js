/**
 * NightPremiumDetail model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.NightPremiumDetail', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idnightPremium'
			},
			{
				name : 'calledToWorkBegin'
			},
			{
				name : 'calledToWorkEnd',type:'float'
			},
			{
				name : 'workDayStartBegin' ,type:'float'
			},
			{
				name : 'workDayStartEnd',type:'float'
			},
			{
				name : 'premiumPercentage'
			},
			{
				name : 'payOn1xOnly'
			},
			{
				name : 'payAt1xOnly'
			},
			{
				name : 'payWorkedOnly'
			},
			{
				name : 'payOnGoldTime'
			},
			{
				name : 'maxHourlyRate'
			},
			{
				name : 'inclTravelAM'
			},
			{
				name : 'inclTravelPM'
			},
			{
				name : 'inclMkupAM'
			},
			{
				name : 'inclMkupPM'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper.getDefaultDateFormat());
				}
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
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
				name : 'updateUser'
			} ]
});