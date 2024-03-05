/**
 * this is the State Min Wage form of detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.stateminimumwages.StateMinimumWageForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'system-stateminimumwageform',
	isDuplicateBtn : false,
	autoScroll : true,
	isShowMostRecent : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	fieldDefaults : {
		labelSeparator : '',
		labelWidth : 100,
		anchor : '100%'
	},
	items : [
	/* hidden field value is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'State Min Wage Id',
		name : 'stateMinimumWageId',
		hidden : true,
		width : '50%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end */
	{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'State',
		bind : {
			store : '{stateList}'
		},
		valueField : 'state',
		displayField : 'state',
		queryMode : 'local',
		maxWidth : 210,
		allowBlank : false,
		name : 'stateCode'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Location',
		bind : {
			store : '{locationCodeList}'
		},
		valueField : 'locationId',
		displayField : 'locationCode',
		queryMode : 'local',
		maxWidth : 210,
		reference : 'locationCmb',
		name : 'locationId'
	}, {
			xtype : 'customnumberfield',
			fieldLabel : 'Hourly Min Wage - Non-Exempt',
			// hideTrigger : true,
			labelWidth : 100,
			decimalPrecision : 2,
			allowBlank : false,
			maxLength : 9,
			maxWidth : 210,
			name : 'minimumWage'
		}, {
			xtype : 'customnumberfield',
			fieldLabel : 'Daily Min Wage - Exempt',
			labelWidth : 85,
			decimalPrecision : 2,
			allowBlank : false,
			maxLength : 9,
			maxWidth : 210,
			margin : '-40 0 0 240',
			name : 'dailyMinWageExempt'
		},{
			xtype : 'customnumberfield',
			fieldLabel : 'Weekly Min Wage - Exempt',
			decimalPrecision : 2,
			allowBlank : false,
			maxLength : 9,
			maxWidth : 210,
			margin : '-40 0 0 480',
			name : 'weeklyMinWageExempt'
		},{
		xtype : 'datefield',
		fieldLabel : 'Effective Date',
		allowBlank : false,
		format : Helper.getDefaultDateFormat(),
		maxWidth : 210,
		name : 'effectiveDate'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'userId'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		}]
	}]

});