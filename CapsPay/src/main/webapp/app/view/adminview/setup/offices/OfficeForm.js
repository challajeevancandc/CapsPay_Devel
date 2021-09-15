/**
 * This is office form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.offices.OfficeForm', {
	extend: 'CapsPay.view.common.CustomForm',
	requires: ['CapsPay.view.common.CustomForm', 'CapsPay.view.common.CustomCombo'],
	xtype: 'setup-officeform',
	isDuplicateBtn: false,
	autoScroll: true,
	bodyPadding: '5 0 5 10',
	layout: 'anchor',
	fieldDefaults: {
		labelWidth: 150,
		labelSeparator: ''
	},
	defaults: {
		xtype: 'customtextfield',
		anchor: '100%',
		maxWidth: 600
	},
	items: [
		/* hidden field is used to save/update/delete the form */
		{
			fieldLabel: 'OfficeId',
			hidden: true,
			name: 'officeId'
		}, {
			fieldLabel: 'UpdateCount',
			hidden: true,
			name: 'updateCount'
		},
		/* end hidden field */
		{
			fieldLabel: 'Abbreviation',
			maxWidth: 300,
			allowBlank: false,
			maxLength: 9,
			name: 'officeAbbreviation'
		}, {
			fieldLabel: 'Office Name',
			maxLength: 45,
			allowBlank: false,
			name: 'officeName'
		}, {
			fieldLabel: 'Line 1',
			maxLength: 45,
			name: 'addressLine1'
		}, {
			fieldLabel: 'Line 2',
			maxLength: 45,
			name: 'addressLine2'
		}, {
			fieldLabel: 'City',
			maxLength: 45,
			name: 'city'
		}, {
			xtype: 'container',
			layout: 'column',
			items: [{
				columnWidth: .5,
				xtype: 'container',
				defaults: {
					labelWidth: 150,
					maxWidth: 500,
					width: '100%'
				},
				layout: {
					type: 'vbox',
					align: 'stretch',
					pack: 'start'
				},
				items: [{
					xtype: 'combo',
					selectOnFocus: true,
					fieldLabel: 'State',
					bind: {
						store: '{stateComboList}'
					},
					listConfig: {
						minWidth: 300
					},
					valueField: 'state',
					displayField: 'name',
					queryMode: 'local',
					reference: 'stateCombo',
					tpl: Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{state} - {name}', '</div>', '</tpl>'),
					name: 'state'
				}, {
					xtype: 'customtextfield',
					minValue: 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel
					// listeners
					hideTrigger: true,
					keyNavEnabled: false,
					mouseWheelEnabled: false,
					fieldLabel: 'Zip',
					maxLength: 10,
					minLength: 5,
					reference: 'txtZip',
					name: 'zip'
				}, {
					xtype: 'combo',
					selectOnFocus: true,
					fieldLabel: 'Country',
					forceSelection: true,
					bind: {
						store: '{countryList}'
					},
					listConfig: {
						minWidth: 300
					},
					value: 'US',
					valueField: 'iso',
					displayField: 'name',
					queryMode: 'local',
					reference: 'countryCombo',
					name: 'country',
					listeners: {
						select: 'onCountrySelect'
					}
				}, {
					xtype: 'checkbox',
					fieldLabel: 'Virtual Office',
					inputValue: 1,
					uncheckedValue: 0,
					name: 'isVirtualOffice'
				}]
			}, {
				columnWidth: .5,
				xtype: 'container',
				layout: {
					type: 'anchor',
					// align:'stretch',
					pack: 'start'
				},
				margin: '0 0 0 10',
				defaults: {
					labelWidth: 60,
					anchor: '100%',
					maxWidth: 300
				},
				items: [{
					xtype: 'customtextfield',
					fieldLabel: 'Phone',
					maxLength: 20,
					name: 'phone'
				}, {
					xtype: 'customtextfield',
					fieldLabel: 'Fax',
					maxLength: 20,
					name: 'fax'
				}, {
					xtype: 'customtextfield',
					fieldLabel: 'Email',
					maxLength: 35,
					name: 'email'
				}, {
					xtype: 'combo',
					selectOnFocus: true,
					fieldLabel: 'Bank Account',
					valueField: 'bankAccountId',
					displayField: 'bankName',
					queryMode: 'local',
					maxWidth: 300,
					reference: 'cmbBankName',
					listConfig: {
						minWidth: 350
					},
					bind: {
						store: '{bankAccountList}'
					},
					name: 'bankId'
				}
				]
			}]
		},
		{
			xtype: 'customtextfield',
			fieldLabel: 'Check Memo',
			maxLength: 255,
			name: 'checkMemo'
		}, {
			xtype: 'container',
			layout: 'hbox',
			padding: '5 5 0 0',
			items: [{
				xtype: 'displayfield',
				fieldLabel: 'Last updated By'
			}, {
				xtype: 'displayfield',
				name: 'updateUser'
			}, {
				xtype: 'displayfield',
				labelSeparator: '',
				margin: '0 0 0 10',
				labelWidth: 15,
				fieldLabel: ' @ '
			}, {
				xtype: 'displayfield',
				margin: '0 0 0 10',
				name: 'updateDatetime'
			}]
		}

	]
});