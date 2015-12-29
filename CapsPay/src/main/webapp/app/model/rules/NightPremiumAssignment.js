/**
 * NightPremiumAssignment model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.NightPremiumAssignment', {
	extend : 'Ext.data.Model',
	idProperty : 'nightPremiumAssignmentId',
	fields : [
			{
				name : 'nightPremiumAssignmentId',
				type : 'int'
			},
			{
				name : 'contractId',
				type : 'int'
			},
			/*{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper
							.getDefaultDateFormat());
				}
			},*/
			{
				name : 'contractUnionId',
				type : 'int'
			},
			{
				name : 'contractUnionScheduleId',
				type : 'int'
			},
			{
				name : 'contractUnionScheduleOccupationId',
				type : 'int'
			},
			{
				name : 'nightPremiumId',
				type : 'int'
			},
			{
				name : 'contractType',
				type : 'string'
			},
			{
				name : 'workZone',
				type : 'string'
			},
			{
				name : 'workState',
				type : 'string'
			},
			{
				name : 'prod',
				type : 'string'
			},
			{
				name : 'budgetTypeId',
				type : 'int'
			},
			{
				name : 'budget',
				type : 'string'
			},
			
			{
				name : 'scheduleName',
				type : 'string'
			},
			{
				name : 'projectCategoryId',
				type : 'int'
			},
			{
				name : 'projectCategory',
				type : 'string'
			},
			{
				name : 'projectSpecialRuleId',
				type : 'int'
			},
			{
				name : 'projectSpecialRule',
				type : 'string'
			},
			{
				name : 'nightPremiumRuleDescription',
				type : 'string'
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
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateUser',
				type : 'int'
			}, {
				name : 'userId',
				type : 'string'
			}]
});