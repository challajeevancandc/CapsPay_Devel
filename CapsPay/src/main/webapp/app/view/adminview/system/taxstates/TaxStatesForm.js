Ext.define('CapsPay.view.adminview.system.taxstates.TaxStatesForm', {
	extend : 'Ext.form.Panel',
	requires : ['Ext.form.Panel', 'Ext.button.Button', 'CapsPay.view.common.CustomTextField', 'Ext.grid.plugin.RowEditing'],
	xtype : 'system-taxstatesForm',
	bodyPadding : '5 10 5 10',
	
	layout : {
		type : 'vbox'
	},
	dockedItems : [{
		xtype : 'toolbar',
		dock : 'top',
		// enableOverflow : true,
		defaults : {
			xtype : 'button'
		},
		items : [{
			text : 'Clear',
			handler : 'onClearBtnClick',
			reference : 'tbClearBtn'
		}, {
			text : 'Save',
			handler : 'onSaveValidateForm',
			iconCls : 'save-icon',
			reference : 'tbSaveBtn'
		}, {
			text : 'Refresh List',
			iconCls : 'refresh-icon',
			handler : 'onRefreshBtnClick',
			reference : 'refreshBtn'
		}]
	}],
	defaults : {
		labelWidth : 150,
		maxWidth : 1000
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [
	/* hidden field value is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'TaxState Id',
		name : 'taxStateId',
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
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			pack : 'start'
		},
		width : '100%',
		defaults : {
			labelWidth : 130
		},
	 },{
		xtype : 'checkbox',
		fieldLabel : 'Non discretionary',
		inputValue : 1,
		uncheckedValue : 0,
		maxWidth:350,
		maxLength : 10,
		name : 'isNondiscretionary'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Affects MPRule',
		maxWidth:350,
		inputValue : 1,
		uncheckedValue : 0,
		maxLength : 10,
		name : 'isAffectsMpRule'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Affects OTRule',
		maxWidth:350,
		maxLength : 10,
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isAffectsOtRule'
	}]
	
});