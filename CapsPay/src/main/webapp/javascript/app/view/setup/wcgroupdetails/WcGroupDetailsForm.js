/**
 * Admin's setup - W/C Group Details form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.wcgroupdetails.WcGroupDetailsForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setupwcgroupdetailsform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 100
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'IdWcGroupDetail',
		hidden : true,
		name : 'id',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'IsDeleted',
		hidden : true,
		name : 'deleted',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '80%',
		defaults : {
			labelWidth : 100
		},
		items : [ {
			xtype : 'combo',
			fieldLabel : 'W/C Code',
			forceSelection : true,
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{wcCodeList}'
			},
			maxWidth : 250,
			width : '40%',
			name : 'wcCode',
			listeners : {
				select : 'onWcCodeSelect'
			}
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Description',
			reference : 'wcCodeDescription',
			margin : '0 0 0 20',
			name : 'description'
		} ]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '80%',
		defaults : {
			labelWidth : 100
		},
		items : [ {
			xtype : 'datefield',
			fieldLabel : 'Effective Date',
			allowBlank : false,
			value : new Date(),
			maxWidth : 250,
			width : '40%',
			name : 'effectiveDate'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Based on Hours',
			margin : '0 0 0 20',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'basedOnHours'
		}

		]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '80%',
		defaults : {
			labelWidth : 100
		},
		items : [ {
			xtype : 'customnumberfield',
			decimalPrecision : 4,
			maxLength : 16,
			fieldLabel : 'Rate',
			allowBlank : false,
			maxWidth : 250,
			width : '40%',
			name : 'rate'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Exclude Corps',
			margin : '0 0 0 20',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'excludeCorps'
		} ]
	}, {
		xtype : 'customnumberfield',
		decimalPrecision : 4,
		maxLength : 16,
		fieldLabel : 'Limit',
		allowBlank : false,
		maxWidth : 250,
		width : '40%',
		name : 'limit'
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