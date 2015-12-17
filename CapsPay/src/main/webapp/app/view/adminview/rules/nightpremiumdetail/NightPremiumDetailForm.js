/**
 * Admin's rules - Night Premium Detail form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.nightpremiumdetail.NightPremiumDetailForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-nightpremiumdetailform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	isDuplicateBtn:true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		//msgTarget : 'side',
		anchor : '100%',
		labelAlign : 'top',
		labelWidth : 100,
		labelSeparator : ''
	// labelStyle: 'font-weight:bold'
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'NightPremium Detail Id',
		hidden : true,
		name : 'nightPremiumDetailId',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	},
	{
		xtype : 'datefield',
		fieldLabel : 'EffectiveDate',
		hidden : true,
		name : 'effectiveDate',
		format : Helper.getDefaultDateFormat(),
//		value : new Date(),
		value:'2001-01-01',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		defaults : {
			xtype : 'customnumberfield',
			margin : '0 0 0 10px',
			maxLength : 9,
			decimalPrecision : 2
		},
		items : [ {
			fieldLabel : 'Called To Work Begin',
			width : '20%',
			maxWidth : 130,
			reference : 'calledToWorkBeginField',
			allowBlank : false,
			name : 'calledToWorkBegin'
		}, {
			fieldLabel : 'Called To Work End',
			width : '20%',
			maxWidth : 130,
			reference : 'calledToWorkEndField',
			allowBlank : false,
			name : 'calledToWorkEnd'
		}, {
			fieldLabel : 'Night Premium Begin',
			width : '20%',
			maxWidth : 130,
			reference : 'workDayStartBeginField',
			allowBlank : false,
			name : 'workDayStartBegin'
		}, {
			fieldLabel : 'Night Premium End',
			width : '20%',
			maxWidth : 130,
			reference : 'workDayStartEndField',
			allowBlank : false,
			name : 'workDayStartEnd'
		}, {
			fieldLabel : 'Premium Percentage',
			width : '20%',
			maxWidth : 130,
			reference : 'premiumPercentageField',
			allowBlank : false,
			name : 'premiumPercentage'
		}, {
			fieldLabel : 'Max Hourly Rate',
			width : '20%',
			decimalPrecision : 6,
			maxWidth : 130,
			reference : 'maximumHourlyRateField',
			/*allowBlank : false,*/
			name : 'maximumHourlyRate'
		}

		]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		defaults : {
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			margin : '0 0 0 10px'
		},
		items : [ {
			fieldLabel : 'Pay On 1x Only',
			width : '20%',
			maxWidth : 130,
			reference : 'payOn1xOnlyCheckBox',
			name : 'payOn1xOnly'
		}, {
			fieldLabel : 'Pay at 1x Only',
			width : '20%',
			maxWidth : 130,
			margin : '0 0 0 10px',
			reference : 'payAt1xOnlyCheckBox',
			name : 'payAt1xOnly'
		}, {
			fieldLabel : 'Pay Worked Only',
			width : '20%',
			maxWidth : 130,
			margin : '0 0 0 10px',
			name : 'payWorkedOnly'
		}, {
			fieldLabel : 'Pay On Gold Time',
			width : '20%',
			maxWidth : 130,
			name : 'payOnGoldTime'
		}]
	},{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		defaults : {
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			margin : '0 0 0 10px'
		},
		items : [ {
			fieldLabel : 'Include Travel AM',
			width : '20%',
			maxWidth : 130,
			name : 'includeTravelAM'
		}, {
			fieldLabel : 'Include Travel PM',
			width : '20%',
			maxWidth : 130,
			name : 'includeTravelPM'
		}, {
			fieldLabel : 'Include Makeup AM',
			width : '20%',
			maxWidth : 130,
			name : 'includeMakeupAM'
		}, {
			fieldLabel : 'Include Makeup PM',
			width : '20%',
			maxWidth : 130,
			name : 'includeMakeupPM'
		} ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 10',
		items : [ {
			xtype : 'displayfield',
			width : '25%',
			maxWidth : 140,
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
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
		} ]
	} ]
});