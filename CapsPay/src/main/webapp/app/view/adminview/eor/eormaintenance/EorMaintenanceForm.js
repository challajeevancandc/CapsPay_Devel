/**
 * Eor - Eor maintenance form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.eormaintenance.EorMaintenanceForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'eor-maintenanceform',
	autoScroll : true,
	bodyPadding : '5 10 5 10',
	// gridReference : 'eorStatusGrid',
	layout : {
		type : 'column'
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [{
		columnWidth : 0.50,
		maxWidth : 550,
		xtype : 'form',
		layout : 'anchor',
		border : false,
		defaults : {
			xtype : 'customtextfield',
			labelWidth : 130,
			// maxWidth : 500,
			anchor : '100%'
		},
		fieldDefaults : {
			anchor : '100%'
		},
		items : [
		/*
		 * hidden field is used to save the form details
		 */
		{
			xtype : 'customtextfield',
			hidden : true,
			fieldLabel : 'Ideor',
			name : 'eorId'
		}, {
			xtype : 'customtextfield',
			hidden : true,
			fieldLabel : 'UpdateCount',
			name : 'updateCount'
		},
		/* end of hidden field */
		{
			xtype : 'fieldcontainer',
			layout : {
				type : 'hbox',
				// align : 'stretch',
				pack : 'start'
			},
			defaultType : 'customtextfield',
			items : [{
				fieldLabel : 'Corp Code',
				name : 'corpCode',
				maxLength : 8,
				labelWidth : 130,
				allowBlank : false,
				maxWidth : 220,
				flex : 1
			}, {
				fieldLabel : 'MasterTax Code',
				xtype : 'customtextfield',
				margin : '0 0 0 10',
				maxWidth : 250,
				labelWidth : 110,
				maxLength : 8,
				allowBlank : false,
				name : 'mastertaxCode',
				flex : 1
			}]
		}, {
			fieldLabel : 'Corp Name',
			maxLength : 45,
			maxWidth : 480,
			allowBlank : false,
			name : 'corpName'
		}, /*
			 * { fieldLabel : 'DBA Name', maxLength : 45, maxWidth : 480, name : 'dbaName' },
			 */{
			fieldLabel : 'Fed Id',
			maxLength : 10,
			maxWidth : 250,
			name : 'fedId'
		}, {
			fieldLabel : 'Address 1',
			maxLength : 45,
			maxWidth : 480,
			name : 'address1'
		}, {
			fieldLabel : 'Address 2',
			maxLength : 45,
			maxWidth : 480,
			name : 'address2'
		}, {
			fieldLabel : 'City',
			maxLength : 45,
			maxWidth : 480,
			name : 'city'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'State',
			valueField : 'state',
			displayField : 'name',
			queryMode : 'local',
			bind : {
				store : '{stateComboList}'
			},
			maxWidth : 350,
			reference : 'stateCombo',
			tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{state} - {name}', '</div>', '</tpl>'),
			name : 'state'
		}, {
			fieldLabel : 'Zip',
			maxLength : 10,
			maxWidth : 220,
			reference : 'txtZip',
			name : 'zip'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Country',
			valueField : 'iso',
			displayField : 'name',
			value : 'US',
			queryMode : 'local',
			bind : {
				store : '{countryList}'
			},
			maxWidth : 350,
			allowBlank : false,
			// forceSelection : true,
			reference : 'countryCombo',
			name : 'country',
			listeners : {
				select : 'onCountrySelect'
			}
		}, {
			xtype : 'customnumberfield',
			decimalPrecision : 2,
			minValue : 0,
			fieldLabel : 'Max Pmt Amt',
			maxLength : 10,
			maxValue : 9999999,
			maxWidth : 220,
			name : 'maximumPaymentAmount'
		}, {
			xtype : 'textfield',
			fieldLabel : 'Logo Path',
			maxLength : 200,
			maxWidth : 480,
			name : 'logoPath'
		}, {
			xtype : 'textfield',
			fieldLabel : 'Export Dir',
			maxLength : 200,
			maxWidth : 480,
			allowBlank : false,
			name : 'exportDirectory'
		}, {
			fieldLabel : 'Accountmate Db',
			maxLength : 45,
			maxWidth : 480,
			name : 'accountmateDb'
		}, {
			fieldLabel : 'Employer Number',
			maxLength : 10,
			maxWidth : 480,
			name : 'employerNumber'
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Last Invoice No.',
			name : 'lastInvoiceNum'
		},{
			xtype : 'container',
			layout : {
				type : 'hbox',
				align : 'stretch'
			},
			maxWidth : 550,
			anchor : '100%',
			items : [{
				xtype : 'checkboxfield',
				fieldLabel : 'Force SUI on Res',
				labelWidth : 130,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isForceSuiOnRes'
			}, {
				xtype: 'checkboxfield',
				fieldLabel: 'Copy Check File In Export Path',
				checked: true,
				labelWidth : 219,
				margin : '0 0 0 100',
				inputValue: 1,
				uncheckedValue: 0,
				name: 'isCopyCheckFileInExportPath',
				reference: 'isCopyCheckFileInExportPath'
			}]
		}, {
			xtype : 'checkboxfield',
			fieldLabel : 'Is Active',
			checked : true,
			inputValue : 1,
			uncheckedValue : 0,
			name : 'isActive'
		}, {
			xtype : 'container',
			layout : {
				type : 'hbox',
				align : 'stretch'
			},
			maxWidth : 480,
			anchor : '100%',
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Last updated By',
				labelWidth : 130
			// name : 'updateUser'
			}, {
				xtype : 'displayfield',
				name : 'userId'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 10',
				labelWidth : 15,
				fieldLabel : ' @ '
			}, {
				xtype : 'displayfield',
				flex : 1,
				name : 'updateDatetime'
			}]
		}]
	}, {
		columnWidth : 0.50,
		maxWidth : 220,
		xtype : 'container',
		border : false,
		bodyPadding : 10,
		height : 300,
		items : [{
			xtype : 'label',
			text : 'W2 Period Information'
		}, {
			xtype : 'grid',
			autoScroll : true,
			flex : 1,
			maxHeight : 100,
			border : true,
			reference : 'eorStatusGrid',
			bind : {
				store : '{eorStatusList}'
			},
			columns : [{
				text : 'eorStatusId',
				minWidth : 100,
				hidden : true,
				dataIndex : 'eorStatusId'
			}, {
				text : 'eorId',
				minWidth : 100,
				hidden : true,
				dataIndex : 'eorId'
			}, {
				text : 'Year',
				minWidth : 100,
				dataIndex : 'eorYear'
			}, {
				text : 'Status',
				minWidth : 100,
				dataIndex : 'status',
				flex : 1
			}],
			listeners : {
				itemclick : 'onEORStatusSelect'
			}
		}, {
			xtype : 'datefield',
			width : 140,
			fieldLabel : 'W2 Period Last Work Date',
			labelAlign : 'top',
			format : Helper.getDefaultDateFormat(),
			reference : 'txtW2PeriodLastWorkDate',
			name : 'w2PeriodLastWorkDate'
		}, {
			xtype : 'textarea',
			width : 250,
			fieldLabel : 'System Message',
			emptyText : 'Enter system message here..',
			labelAlign : 'top',
			vtype : 'spaceNotAllowed',
			name : 'systemMessage'
		}]
	}]
});