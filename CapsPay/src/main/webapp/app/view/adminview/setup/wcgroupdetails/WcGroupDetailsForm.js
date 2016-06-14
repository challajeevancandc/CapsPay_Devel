/**
 * Admin's setup - W/C Group Details form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetailsForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-wcgroupdetailsform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelSeparator : ''
	},
	defaults : {
		labelWidth : 100
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'WcGroupDetail Id',
		hidden : true,
		name : 'wcGroupDetailId',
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
		xtype : 'container',
		layout : 'hbox',
		anchor : '80%',
		margin : '0 0 5px 0',
		defaults : {
			labelWidth : 100
		},
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'W/C Code',
			allowBlank : false,
			forceSelection : true,
			valueField : 'wcCodeId',
			displayField : 'wcCode',
			queryMode : 'local',
			bind : {
				store : '{wcCodeList}'
			},
			maxWidth : 210,
			width : '40%',
			name : 'wcCodeId',
			listeners : {
				change : 'onWcCodeSelect'
			}
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Description',
			reference : 'wcCodeDescription',
			margin : '0 0 0 20',
			name : 'description'
		} ]
	}, {
		xtype : 'container',
		margin : '5px 0 5 0',
		layout : 'hbox',
		anchor : '80%',
		defaults : {
			labelWidth : 100
		},
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Sub W/C Code',
			width : '70%',
			maxLength : 20,
			maxWidth : 210,
			name : 'subWorkersCompCode'
		} ]
	}, { xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		anchor : '80%',
		defaults : {
			labelWidth : 100
		},
		items : [{
			xtype : 'datefield',
			fieldLabel : 'Effective Date',
			allowBlank : false,
			format : Helper.getDefaultDateFormat(),
			maxWidth : 210,
			width : '40%',
			name : 'effectiveDate'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Based on Hours',
			labelWidth : 150,
			margin : '0 0 0 20',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'isBasedOnHours'
		}]
	}, {
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		anchor : '80%',
		defaults : {
			labelWidth : 100
		},
		items : [ {
			xtype : 'customnumberfield',
			decimalPrecision : 6,
			maxLength : 16,
			fieldLabel : 'Rate',
			maxWidth : 210,
			width : '40%',
			name : 'rate'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Exclude Corps',
			labelWidth : 150,
			margin : '0 0 0 20',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'isExcludeCorporations'
		} ]
	},{
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		anchor : '80%',
		defaults : {
			labelWidth : 100
		},
		items : [ {
			xtype : 'customnumberfield',
			decimalPrecision : 4,
			maxLength : 16,
			fieldLabel : 'Limit',
			maxWidth : 210,
			width : '40%',
			name : 'limit'
		}, {
			xtype : 'checkbox',
			fieldLabel : "Employee Worker's Comp",
			labelWidth : 150,
			margin : '0 0 0 20',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'isEmployeeWorkersComp'
		} ]
	},/* {
		xtype : 'customnumberfield',
		decimalPrecision : 4,
		maxLength : 16,
		fieldLabel : 'Limit',
		maxWidth : 210,
		width : '40%',
		name : 'limit'
	},*/{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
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
		} ]
	} ]
});