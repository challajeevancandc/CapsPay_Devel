/**
 * This is union form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.unions.UnionForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm', 'CapsPay.view.common.CustomCombo'],
	xtype : 'setup-unionform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : '5 0 5 10',
	layout : 'anchor',
	fieldDefaults : {
		labelWidth : 150,
		labelSeparator : ''
	},
	defaults : {
		xtype : 'customtextfield',
		maxWidth : 600,
		anchor : '100%'
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		fieldLabel : 'UnionLocalId',
		hidden : true,
		name : 'unionLocalId'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end hidden field */
	{
		fieldLabel : 'Union Id',
		maxWidth : 300,
		allowBlank : false,
		maxLength : 20,
		name : 'unionId'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Description',
		maxLength : 250,
		name : 'description'
	}, {
		fieldLabel : 'Parent Union',
		maxLength : 20,
		maxWidth : 300,
		name : 'parentUnion'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Non-Union',
		inputValue : 1,
		uncheckedValue : 0,
		name : 'nonUnion'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Allow Premium Overtime',
		inputValue : 1,
		uncheckedValue : 0,
		name : 'allowOtPremium'
	},{
		xtype : 'checkbox',
		fieldLabel : 'Use nondiscretionary paycodes for MP and OT rules',
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isUseNondiscretionaryPaycodes'
	}, {
		fieldLabel : 'Address 1',
		maxLength : 40,
		name : 'address1'
	}, {
		fieldLabel : 'Address 2',
		maxLength : 40,
		name : 'address2'
	}, {
		fieldLabel : 'City',
		maxLength : 20,
		name : 'city'
	}, {
		xtype : 'container',
		layout : 'column',
		items : [{
			columnWidth : .5,
			xtype : 'container',
			defaults : {
				labelWidth : 150,
				maxWidth : 400,
				width : '100%'
			},
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'State',
				bind : {
					store : '{stateComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				valueField : 'state',
				displayField : 'name',
				queryMode : 'local',
				reference : 'stateCombo',
				tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{state} - {name}', '</div>', '</tpl>'),
				name : 'state'
			}, {
				xtype : 'customtextfield',
				minValue : 0, // prevents negative numbers
				// Remove spinner buttons, and arrow key and mouse wheel
				// listeners
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				fieldLabel : 'Zip',
				maxLength : 10,
				reference : 'zipField',
				name : 'zip'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Country',
				forceSelection : true,
				bind : {
					store : '{countryList}'
				},
				listConfig : {
					minWidth : 300
				},
				value : 'US',
				valueField : 'iso',
				displayField : 'name',
				queryMode : 'local',
				reference : 'countryCombo',
				name : 'country',
				listeners : {
					select : 'onCountrySelect'
				}
			}]
		}, {
			columnWidth : .5,
			xtype : 'container',
			layout : {
				type : 'anchor',
				// align:'stretch',
				pack : 'start'
			},
			margin : '0 0 0 20',
			defaults : {
				labelWidth : 60,
				maxWidth : 300,
				anchor : '100%'
			},
			items : [{
				xtype : 'numberfield',
				fieldLabel : 'Phone 1',
				allowDecimals : false,
				hideTrigger : true,
				keyNavEnabled : false,
				maxLength : 20,
				name : 'phone1'
			}, {
				xtype : 'numberfield',
				fieldLabel : 'Phone 2',
				allowDecimals : false,
				hideTrigger : true,
				keyNavEnabled : false,
				maxLength : 20,
				width : '50%',
				name : 'phone2'
			}, {
				xtype : 'numberfield',
				allowDecimals : false,
				hideTrigger : true,
				keyNavEnabled : false,
				fieldLabel : 'Fax',
				maxLength : 20,
				name : 'fax'
			}]
		}]
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Email',
		maxLength : 90,
		name : 'email'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUserId'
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
	}

	]
});