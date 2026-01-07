/**
 * Admin's setup - Deduction Limit form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.deductionlimits.DeductionLimitForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'setup-deductionlimitform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelWidth : 150,
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Deduction Limit Id',
		hidden : true,
		name : 'deductionLimitId',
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
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Deduction Class',
		forceSelection : true,
		allowBlank : false,
		anchor : '70%',
		maxWidth : 400,
		valueField : 'symmetryTaxId',
		displayField : 'description',
		queryMode : 'local',
		bind : {
			store : '{deductionClassList}'
		},
		reference : 'cmbDeductionClass',
		name : 'symmetryTaxId'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Year',
		allowBlank : false,
		allowDecimals : false,
		hideTrigger : true,
		keyNavEnabled : false,
		mouseWheelEnabled : false,
		anchor : '70%',
		maxLength : 4,
		maxWidth : 250,
		name : 'year'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Ytd Limit',
		allowBlank : false,
		decimalPrecision : 2,
		anchor : '70%',
		maxWidth : 250,
		maxLength : 16,
		name : 'ytdLimit'
	}, {
            xtype : 'container',
            layout : 'hbox',
            items : [
                {
                    xtype : 'customnumberfield',
                    fieldLabel : 'Min Age For Catch Up',
                    decimalPrecision : 0,
                    margin : '0 0 5 0',
                    /*
                     * allowDecimals : false, hideTrigger : true, keyNavEnabled : false, mouseWheelEnabled : false, hideTriggers : true,
                     */
                    anchor : '70%',
                    maxWidth : 250,
                    maxLength : 4,
                    reference : 'nfMinAgeForCatchUp',
                    name : 'minimumAgeForCatchUp'
                }, {
                    xtype : 'customnumberfield',
                    fieldLabel : 'Min Age For Super Catch Up',
                    decimalPrecision : 0,
                    margin : '0 0 0 15',
                    anchor : '70%',
                    maxWidth : 250,
                    labelWidth: 155,
                    minValue: 0,
                    maxLength : 3,
                    reference : 'nfMinAgeForSuperCatchUp',
                    name : 'minimumAgeForSuperCatchUp'
                }, {
                    xtype : 'customnumberfield',
                    fieldLabel : 'Max Age For Super Catch Up',
                    decimalPrecision : 0,
                    margin : '0 0 0 15',
                    maxWidth : 250,
                    labelWidth: 160,
                    maxLength: 3,
                    minValue: 0,
                    maxValue: 100,
                    reference : 'nfMaxAgeForSuperCatchUp',
                    name : 'maximumAgeForSuperCatchUp'
                }
            ]
    }, {
		xtype : 'customnumberfield',
		fieldLabel : 'Catch Up Limit',
		decimalPrecision : 2,
		/*
		 * hideTrigger : true, keyNavEnabled : false, mouseWheelEnabled : false, hideTriggers : true,
		 */
		anchor : '70%',
		maxWidth : 250,
		maxLength : 16,
		reference : 'nfCatchUpLimit',
		name : 'catchUpLimit'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Super Catch Up Limit',
		decimalPrecision : 2,
		anchor : '70%',
		maxWidth : 250,
		maxLength : 16,
		reference : 'nfSuperCatchUpLimit',
		name : 'superCatchUpLimit'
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