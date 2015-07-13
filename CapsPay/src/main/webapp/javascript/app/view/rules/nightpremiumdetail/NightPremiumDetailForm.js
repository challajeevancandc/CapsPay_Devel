/**
 * Admin's rules - Night Premium Detail form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.rules.nightpremiumdetail.NightPremiumDetailForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-nightpremiumdetailform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	isDuplicateBtn:true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 100
	},
	fieldDefaults : {
		msgTarget : 'side',
		anchor : '100%',
		labelAlign : 'top'
	// labelStyle: 'font-weight:bold'
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'id NightPremium',
		hidden : true,
		name : 'id',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		items : [ {
			xtype : 'textfield',
			fieldLabel : 'Called To Work Begin',
			width : '15%',
			maxWidth : 130,
			name : 'calledToWorkBegin'
		}, {
			xtype : 'textfield',
			fieldLabel : 'Called To Work End',
			width : '15%',
			maxWidth : 130,
			margin : '0 0 0 10px',
			name : 'calledToWorkEnd'
		}, {
			xtype : 'textfield',
			fieldLabel : 'Night Premium Begin',
			width : '15%',
			maxWidth : 130,
			margin : '0 0 0 10px',
			name : 'workDayStartBegin'
		}, {
			xtype : 'textfield',
			fieldLabel : 'Night Premium End',
			width : '15%',
			maxWidth : 130,
			margin : '0 0 0 10px',
			name : 'workDayStartEnd'
		}, {
			xtype : 'textfield',
			fieldLabel : 'Premium Percentage',
			width : '15%',
			maxWidth : 130,
			margin : '0 0 0 10px',
			name : 'premiumPercentage'
		}, {
			xtype : 'textfield',
			fieldLabel : 'Max Hourly Rate',
			width : '15%',
			maxWidth : 130,
			margin : '0 0 0 10px',
			name : 'maxHourlyRate'
		}

		]
	}, {
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0
		},
		items : [ {
			fieldLabel : 'Pay On 1x Only',
			width : '11%',
			maxWidth : 110,
			name : 'payOn1xOnly'
		}, {
			fieldLabel : 'Pay at 1x Only',
			width : '10%',
			maxWidth : 100,
			name : 'payAt1xOnly'
		}, {
			fieldLabel : 'Pay Worked Only',
			width : '11%',
			maxWidth : 120,
			name : 'payWorkedOnly'
		}, {
			fieldLabel : 'Pay On Gold Time',
			width : '13%',
			maxWidth : 120,
			name : 'payOnGoldTime'
		}, {
			fieldLabel : 'Include Travel AM',
			width : '13%',
			maxWidth : 120,
			name : 'inclTravelAM'
		}, {
			fieldLabel : 'Include Travel PM',
			width : '13%',
			maxWidth : 120,
			name : 'inclTravelPM'
		}, {
			fieldLabel : 'Include Makeup AM',
			width : '15%',
			maxWidth : 130,
			name : 'inclMkupAM'
		}, {
			fieldLabel : 'Include Makeup PM',
			width : '13%',
			maxWidth : 120,
			name : 'inclMkupPM'
		} ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		// anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
		}, {
			xtype : 'tbspacer',
			width : 50
		}, {
			xtype : 'label',
			text : ' @ '
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			fieldLabel : '',
			name : 'updateDatetime'
		} ]
	} ]
});