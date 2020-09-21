/**
 * Main's eor - Eor Employee -> Deductions view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeCorporation', {
	extend : 'Ext.container.Container',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters'],
	xtype : 'eoremployee-corporation',
	// added property to get the grid object and form
	// dynamically
	gridReference : 'eoremployeecorporationGrid',
	formReference : 'eoremployeecorporationForm',
	bodyPadding : '10 10 20 10',
	autoScroll : true,
	// End
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'form',
		border : false,
		reference : 'eorEmployeeCorporationForm',
		bodyPadding : 5,
		margin : '5 0 0 0',
		defaults : {
			labelSeparator : '',
			labelWidth : 120
		},
		layout : {
			type : 'vbox',
			align : 'stretch',
			pack : 'start'
		},
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'eorEmployeeCorporation Id',
			hidden : true,
			name : 'eorEmployeeCorporationId',
			anchor : '70%'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'UpdateCount',
			hidden : true,
			name : 'updateCount',
			anchor : '70%'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Federal TIN/EIN',
			margin : '5 0 0 5',
			anchor : '25%',
			maxWidth : 250,
			allowBlank : false,
			maxLength : 9,
			minLength : 9,
			reference : 'txtEorCorpFEIN',
			name : 'fedId',
			listeners : {
				blur : 'onFEINCheck'
			}
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Corporate Name',
			margin : '5 0 0 5',
			anchor : '30%',
			maxWidth : 300,
			maxLength : 45,
			allowBlank : false,
			reference : 'txtEorCorpName',
			name : 'corpName'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Active',
			valueField : 'statusId',
			displayField : 'corpStatus',
			value : '1',
			queryMode : 'local',
			forceSelection : true,
			anchor : '23%',
			maxWidth : 230,
			margin : '5 0 0 5',
			bind : {
				store : '{employeeCorpStatusList}'
			},
			name : 'isActive'
		}, {
			xtype : 'fieldcontainer',
			layout : {
				type : 'hbox',
				pack : 'start'
			},
			defaults : {
				labelWidth : 120,
				labelSeparator : ''
			},
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'Address1',
				margin : '5 0 0 5',
				width : '30%',
				maxWidth : 300,
				name : 'address1',
				reference : 'corpAddress1',
				maxLength : 50
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Address2',
				margin : '5 0 0 10',
				width : '30%',
				maxWidth : 300,
				name : 'address2',
				reference : 'corpAddress2',
				maxLength : 50
			}]
		}, {
			xtype : 'fieldcontainer',
			layout : {
				type : 'hbox',
				pack : 'start'
			},
			defaults : {
				labelWidth : 120,
				labelSeparator : ''
			},
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'City',
				margin : '0 0 0 5',
				width : '30%',
				maxWidth : 300,
				maxLength : 50,
				reference : 'corpCity',
				name : 'city'
			}, {
				xtype : 'fieldcontainer',
				// anchor : '100%',
				layout : {
					type : 'hbox',
					pack : 'start'
				},
				defaults : {
					labelSeparator : ''
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'State',
					labelWidth : 120,
					valueField : 'state',
					displayField : 'state',
					queryMode : 'local',
					tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{state} - {name}', '</div>', '</tpl>'),
					anchor : '20%',
					maxWidth : 200,
					margin : '0 0 0 10',
					bind : {
						store : '{stateComboCorpList}'
					},
					listConfig : {
						minWidth : 200
					},
					reference : 'cmbEorCorpState',
					name : 'state'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					forceSelection : true,
					fieldLabel : 'Country',
					labelWidth : 60,
					valueField : 'iso',
					displayField : 'name',
					value : Helper.getDefaultCountry(),
					queryMode : 'local',
					value : 'US',
					reference : 'cmbEorCorpCountry',
					anchor : '30%',
					maxWidth : 300,
					margin : '0 0 0 10',
					bind : {
						store : '{countryCorpList}'
					},
					listConfig : {
						minWidth : 200
					},
					listeners : {
						select : 'onCountryComboCorpSelect'
					},
					name : 'country'
				}]
			}]
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Zip',
			hideTrigger : true,
			keyNavEnabled : false,
			mouseWheelEnabled : false,
			margin : '0 0 0 5',
			anchor : '23%',
			maxWidth : 230,
			maxLength : 10,
			reference : 'cmbEorCorpZip',
			name : 'zip'
		}, {
			xtype : 'fieldcontainer',
			layout : {
				type : 'hbox',
				pack : 'start'
			},
			defaults : {
				xtype : 'checkbox',
				labelWidth : 160,
				labelSeparator : '',
				width : '30%',
				maxWidth : 300,
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [{
				fieldLabel : 'Same as Permanent Address',
				margin : '5 0 0 5',
				reference : 'sameAsPermanentAddress',
				name : 'isSameAsPermanentAddress',
				listeners : {
					change : 'onSameAsPermanentAddressChange'
				}
			}, {
				fieldLabel : 'Same as Mailing Address',
				margin : '5 0 0 10',
				reference : 'sameAsMailingAddress',
				name : 'isSameAsMailingAddress',
				listeners : {
					change : 'onSameAsMailingAddressChange'
				}
			}]
		}, {
			xtype : 'fieldcontainer',
			layout : {
				type : 'hbox',
				pack : 'start'
			},
			defaults : {
				labelWidth : 120,
				labelSeparator : ''
			},
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Update UserId',
				margin : '5 0 0 5',
				width : '30%',
				maxWidth : 300,
				name : 'userId'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Update Date',
				margin : '5 0 0 10',
				width : '30%',
				maxWidth : 300,
				name : 'updateDatetime'
			}]
		}]
	}, {
		xtype : 'fieldset',
		title : 'Corporation State IDs',
		reference : 'fieldSetCorpState',
		// hidden : true,
		margin : '0 0 0 60',
		collapsible : false,
		maxWidth : 600,
		width : '100%',
		cls : 'garnishmentTab',
		items : [{
		/*
		 * xtype : 'form', border : false, reference : 'eorEmployeeCorporationStateForm', bodyPadding : 5, margin : '5 0 0 0', layout : { type : 'vbox', pack : 'start', align : 'stretch' }, items : []
		 */
		}]
	}

	]

});