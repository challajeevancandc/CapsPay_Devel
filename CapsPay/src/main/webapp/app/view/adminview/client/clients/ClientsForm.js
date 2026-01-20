/**
 * Client - clients form view
 *
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clients.ClientsForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'client-clientsform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelSeparator : '',
		labelWidth : 140
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Client Id',
		reference : 'txtClientId',
		hidden : true,
		name : 'clientId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		xtype : 'container',
		layout : 'column',
		items : [{
			columnWidth : .45,
			maxWidth : 520,
			xtype : 'container',
			layout : {
				type : 'vbox',
				pack : 'start',
				align : 'stretch'
			},
			defaults : {
				labelWidth : 140,
				width : '100%'
			},
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'Client Name',
				selectOnFocus : true,
			    validator: function(v) {
					var tn = v.length;
					var value = v.replace(/[^\x00-\x7F]/g, "");
		        	return (value.length === tn) ? true : "Client Name Contains non-ASCII Characters.";
			    },
				maxWidth : 470,
				maxLength : 100,
				allowBlank : false,
				reference : 'txtClientName',
				name : 'clientName',
				listeners : {
					blur : 'onClientNameEnter'
				}
			}, {
				xtype : 'fieldcontainer',
				maxWidth : 470,
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					width : '50%',
					labelWidth : 140
				},
				items : [{
					xtype : 'customtextfield',
					fieldLabel : 'Client Number',
					name : 'amCustomerNum',
					allowBlank : false,
					maxLength : 8,
					maxWidth : 220
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'FEIN Number',
					margin : '0 0 0 10',
					labelWidth : 100,
					flex : 1,
					reference : 'txtFeinNumber',
					minLength : 9,
					maxLength : 10,
					maskType : 'fein',
					maskRe : /[+0-9]/,
					name : 'feinNumber'
				}]
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Client Type',
				valueField : 'lookupId',
				displayField : 'value',
				allowBlank : false,
				queryMode : 'local',
				bind : {
					store : '{clientTypeComboList}'
				},
				name : 'clientTypeId',
				reference : 'clientTypeCmb',
				maxWidth : 300,
				listeners : {
					change : 'onClienTypeSelect'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Tracking Key Set',
				name : 'trackingKeySetId',
				valueField : 'trackingKeySetId',
				displayField : 'setName',
				queryMode : 'local',
				value : '3',
				allowBlank : false,
				reference : 'trackingKeySetCombo',
				bind : {
					store : '{trackingKeySetComboList}'
				},
				maxWidth : 300
			},{
				xtype : 'combo',
				fieldLabel : 'Default Project Category',
				selectOnFocus : true,
				width : '50%',
				maxWidth : 300,
				valueField : 'lookupId',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{projectCategoryList}'
				},
				reference : 'projectCategoryCmb',
				name : 'projectCategoryId'
			}, {
				xtype : 'container',
				width : '100%',
				maxWidth : 470,
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 140,
					width : '50%'
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Default Department',
					valueField : 'lookupId',
					displayField : 'value',
					maxWidth : 220,
					name : 'departmentId',
					queryMode : 'local',
					bind : {
						store : '{defaultDepartmentComboList}'
					},
					reference : 'departmentCmb'
				}, {
					xtype : 'textfield',
					fieldLabel : 'User Id Prefix',
					margin : '0 0 0 10',
					labelWidth : 100,
					maxLength : 9,
					flex : 1,
					reference : 'txtUserIdPrefix',
					name : 'userIdPrefix'
				}]
			}, {
				xtype : 'container',
				width : '100%',
				maxWidth : 470,
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					inputValue : 1,
					uncheckedValue : 0
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'Waive Mp',
					name : 'waiveMp',
					reference : 'cbWaiveMp',
					labelWidth : 140,
					width : 177
				}, {
					xtype : 'textfield',
					style : 'visibility : hidden',
					submitValue : false,
					flex : 1
				}, {
					xtype : 'checkbox',
					labelWidth : 160,
					width : 180,
					labelAlign : 'right',
					fieldLabel : 'Use CostCode Mapping',
					name : 'useCostcodeMapping'
				}]
			}, {
				xtype : 'container',
				width : '100%',
				maxWidth : 470,
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 140
				},
				items : [{
					xtype : 'customtextfield',
					fieldLabel : 'Home Venue',
					flex : 1,
					maxWidth : 300,
					maxLength : 10,
					name : 'homeVenue'
				}]
			}, {
				xtype : 'container',
				width : '100%',
				maxWidth : 470,
				layout : {
					type : 'hbox',
					pack : 'start',
					align : 'stretch'
				},
				defaults : {
					inputValue : 1,
					uncheckedValue : 0
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'Active',
					labelWidth : 140,
					width : 177,
					reference : 'rfActive',
					name : 'isActive'
				}, {
					xtype : 'textfield',
					style : 'visibility : hidden',
					submitValue : false,
					flex : 1
				}, {
					xtype : 'checkbox',
					labelWidth : 240,
					width : 260,
					labelAlign : 'right',
					fieldLabel : 'Unlock Commercial Job-title Pay-Rates',
					checked : true,
					name : 'unlockCommercialOccPayRates'
				}]
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Report Group',
				name : 'reportGroupId',
				allowBlank : false,
				valueField : 'reportGroupId',
				displayField : 'reportGroupCode',
				queryMode : 'local',
				listConfig : {
					minWidth : 400
				},
				bind : {
					store : '{reportGroupComboList}'
				},
				maxWidth : 300
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Disk Format',
				name : 'diskFormatId',
				valueField : 'diskFormatId',
				displayField : 'diskFormat',
				queryMode : 'local',
				bind : {
					store : '{diskFormatComboList}'
				},
				maxWidth : 300
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Cost Group',
				name : 'costGroupId',
				valueField : 'costGroupId',
				displayField : 'costGroup',
				queryMode : 'local',
				bind : {
					store : '{costGroupComboList}'
				},
				maxWidth : 300
			},{
				xtype : 'container',
				width : '100%',
				maxWidth : 470,
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 140,
					width : '50%'
				},
			items : [{
				xtype : 'datefield',
				fieldLabel : 'Start Of 1st WorkPeriod (blank or start of 2013)',
				name : 'startOfWorkPeriod',
				reference : 'startOfWorkPeriodField',
				format : Helper.getDefaultDateFormat(),
				minValue : '2013-12-25',
				maxValue : '2014-01-08',
				maxWidth : 250
				}, {
					xtype : 'textfield',
					style : 'visibility : hidden',
					submitValue : false,
					flex : 1
				}, {
				xtype : 'checkbox',
				labelWidth : 160,
				width : 180,
				labelAlign : 'right',
				fieldLabel : 'Volume Based Rebate',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isVolumeBasedRebate'
			}]
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Client Parent',
				name : 'clientParentId',
				valueField : 'clientId',
				displayField : 'clientName',
				reference : 'clientParentCombo',
				queryMode : 'local',
				listConfig : {
					minWidth : 400
				},
				bind : {
					store : '{clientParentComboList}'
				},
				maxWidth : 400,
				listeners : {
					specialkey : 'onClientEnter'
				}
			}, {
				xtype : 'container',
				width : '100%',
				maxWidth : 470,
				layout : {
					type : 'hbox',
					align : 'stretch'
				},
				defaults : {
					labelWidth : 140,
					width : '50%',
					inputValue : 1,
					uncheckedValue : 0
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'Auto Timecard Refresh',
					name : 'isAutoTimecardRefresh'
				}, {
					xtype : 'textfield',
					style : 'visibility : hidden',
					submitValue : false,
					flex : 1
				}, {
					xtype : 'checkbox',
					labelWidth : 160,
					width : 180,
					labelAlign : 'right',
					fieldLabel : 'Self Insured',
					name : 'isSelfInsured'
				}]
			}, {
				xtype : 'container',
				width : '100%',
				maxWidth : 470,
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 140,
					width : '50%'
				},
				items : [{
					xtype : 'customtextfield',
					fieldLabel : 'External Client Id',
					maxLength : 40,
					reference : 'externalClientIdField',
					name : 'externalClientId'
				}, {
					xtype : 'numberfield',
					fieldLabel : 'External Client Id Len',
					name : 'externalClientIdLen',
					reference : 'externalClientIdLenField',
					allowDecimals : false,
					maxValue : 99,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel listeners
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					flex : 1,
					maxLength : 40,
					margin : '0 0 0 20'
				}]
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Allow Special Characters for TK Values',
				labelWidth : 140,
				inputValue : 1,
				uncheckedValue : 0,
				reference : 'isAllowSpecialCharacterTKValues',
				name : 'isAllowSpecialCharacterTKValues'
			},{
				xtype : 'container',
				width : '100%',
				maxWidth : 470,
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 140,
					width : '50%'
				},
				items : [{
					xtype : 'combo',
					fieldLabel : 'Training Trust Limit Met',
					labelWidth : 140,
					selectOnFocus : true,
					valueField : 'trainingTrustLimitMet',
					multiSelect : true,
					displayField : 'trainingTrustLimitMet',
					queryMode : 'local',
					bind : {
						store : '{trainingTrustLimitMetList}'
					},
					name : 'trainingTrustLimitMet',
					reference : 'trainingTrustLimitMetCmb',
					maxWidth : 225,
					listConfig : {
						minWidth : 80,
						getInnerTpl : function() {
							return '<div class="x-combo-list-item"><img src="' + Ext.BLANK_IMAGE_URL + '" class="chkCombo-default-icon chkCombo" /> {trainingTrustLimitMet} </div>';
						}
					}
				},{
					xtype : 'checkbox',
					fieldLabel : 'Onboarded to Studio Plus',
					inputValue : 1,
					uncheckedValue : 0,
					flex : 1,
					margin : '0 0 0 20',
					name : 'isOnboardedToStudioPlus',
					reference : 'isOnboardedToStudioPlus',
					listeners : {
					click : 'onOnboardedToStudioPlusChecked'
				}
			}]

			},{

				xtype : 'container',
				width : '100%',
				maxWidth : 470,
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 140,
					width : '50%'
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'Has Pay Period',
					inputValue : 1,
					uncheckedValue : 0,
					checked : true,
					name : 'hasPayPeriod',
					reference : 'hasPayPeriod',
					listeners : {
						click : 'onHasPayPeriodChecked'
					}
				},{
					xtype : 'checkbox',
					itemId : 'isEnabledForAutomationItemId',
					fieldLabel : 'Enabled for Automation',
					inputValue : 1,
					uncheckedValue : 0,
					flex : 1,
					margin : '0 0 0 20',
					name : 'isEnabledForAutomation',
					reference : 'isEnabledForAutomation',
					listeners : {
					click : 'onEnabledForAutomationChecked'
					}
			}]
			},{

				xtype : 'container',
				width : '100%',
				maxWidth : 470,
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 140,
					width : '50%'
				},
				items : [
					{
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'payPeriodSOW',
				displayField : 'payPeriodSOW',
				reference : 'payPeriodSOWCombo',
				queryMode : 'local',
				fieldLabel : ' Pay Period',
				maxWidth : 250,
				name : 'payPeriodSOW',
				bind : {
					store : "{payPeriodSOWList}",
					disabled : '{!hasPayPeriod.checked}'
				},
				listeners: {
					afterRender: function (field) {
						field.setValue('Weekly');
					},
					change: function (combo, newValue) {
						var form = combo.up('form');
						var startDateField = form.down('[reference=payPeriodStartDate]');
						if (!Ext.isEmpty(newValue) && newValue.toLowerCase() === 'Semi-monthly'.toLowerCase()) {
							startDateField.setValue('');
							startDateField.setDisabled(true);
						} else {
							startDateField.setDisabled(false);
						}
					}
				}
			},
				// #11507 new AICP_Member field
			{
				xtype : 'checkbox',
				fieldLabel : 'AICP Member',
				inputValue : 1,
				uncheckedValue : 0,
				flex : 1,
				margin : '0 0 0 20',
				name : 'isAICPMember',
				reference : 'isAICPMember',
				listeners : {
				click : 'onAICPMemberChecked'
				}
			}]
			},{
				xtype : 'fieldcontainer',
				margin : '3 0 0 0',
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start',
					labelSeparator : ''
				},
				items: [{
					xtype : 'datefield',
					fieldLabel : 'Pay Period Start Date',
					name : 'payPeriodStartDate',
					reference : 'payPeriodStartDate',
					bind : {
						disabled : '{!hasPayPeriod.checked}'
					},
					listeners : {
						change : function (field, newValue, oldValue, eOpts) {
							if (newValue) {
								var day = Ext.Date.format(newValue, 'D');
								field.up('form').down('[reference=payPeriodStartDateDay]').setValue(day);
							}else{
								field.up('form').down('[reference=payPeriodStartDateDay]').setValue('');
							}
						}
					},
					maxWidth : 250,
					format : 'm/d/Y'
				}, {
					xtype: 'displayfield',
					maxWidth: 30,
					flex: 1,
					margin: '0 0 0 10',

					style: 'color: blue',
					reference: 'payPeriodStartDateDay',
				}]
			},{
				xtype : 'checkbox',
				fieldLabel : 'Check per Timecard',
				inputValue : 1,
				uncheckedValue : 0,
				maxWidth : 200,
				margin : '0 0 0 0',
				name : 'isPaySheetPerTimecard',
				reference : 'isPaySheetPerTimecard'
			}, {
				xtype : 'form',
				border : false,
				reference : 'clientTrainingTrustLimitMetForm',
				items : [{
					xtype : 'customtextfield',
					fieldLabel : 'clientTrainingTrustLimitMet Id',
					name : 'clientTrainingTrustLimitMetId',
					hidden : true
				}]
			}, {
				xtype : 'container',
				width : '100%',
				maxWidth : 470,
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					width : '50%'
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Last updated By',
					labelWidth : 140,
					name : 'updateUserId'
				}, {
					xtype : 'displayfield',
					fieldLabel : '@',
					labelWidth : 20,
					name : 'updateDatetime',
					margin : '0 0 0 20'
				}]
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Created On',
				labelWidth : 140,
				name : 'createDate',
				reference : 'createDateFld'
			}]
		}, {
			columnWidth : .55,
			xtype : 'container',
			maxWidth : 850,
			margin : '0 0 0 10',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				labelWidth : 160,
				width : '100%'
			},
			items : [{
				xtype : 'textfield',
				fieldLabel : 'Client Email',
				maxLength : 100,
				name : 'clientCoordinatorEmail',
				vtype : 'multipleMails',
				reference : 'clientCoordinatorField',
				maxWidth : 500
			},{
				xtype : 'textfield',
				fieldLabel : 'AKA Name',
				maxLength : 100,
				name : 'akaName',
				reference : 'akaNameField',
				maxWidth : 500
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox',
					align : 'middle'
				},
				defaults : {
					labelWidth : 160,
					width : '50%',
					inputValue : 1,
					uncheckedValue : 0
				},
				items : [
					{
						xtype : 'checkbox',
						fieldLabel : 'Allow External Use',
						name : 'allowClientUse',
						reference : 'allowClientUseCheckBox',
						bind : {
							disabled : '{!rfActive.checked}'
						},
						listeners : {
							change : 'onAllowExternalUseChange'
						},
						maxWidth : 200
					},
					{
						xtype : 'checkbox',
						fieldLabel : 'Hide Gross From Project User',
						labelWidth : 170,
						width : 200,
						name : 'hideGrossFromProjectUser',
						margin : '0 0 0 10'
					},
					{
						xtype : 'checkbox',
						fieldLabel : 'is Egnyte',
						labelWidth : 60,
						width : 85,
						name : 'isEgnyte',
						margin : '0 0 0 10'
					},
					{
						xtype : 'checkbox',
						fieldLabel : '111 MP APPROVED',
						name : 'is111MpApproved',
						labelWidth : 110,
						reference : 'is111MpApproved',
						hidden : true,
						inputValue : 1,
						uncheckedValue : 0,
						margin : '0 0 0 10'
					}
				]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox',
					align : 'middle'
				},
				items : [
					{
						xtype : 'combo',
						fieldLabel : 'Default Project Special Rule',
						name : 'projectSpecialRuleId',
						reference : 'projectSpecialRuleCmb',
						valueField : 'lookupId',
						displayField : 'value',
						queryMode : 'local',
						bind : { store : '{projectSpecialRuleComboList}' },
						labelWidth : 160,
						width : 350
					},
					{
						xtype : 'checkbox',
						fieldLabel : '111 LINE PRODUCER OT APPROVED',
						name : 'is111LineProducerOtApproved',
						reference : 'is111LineProducerOtApproved',
						labelWidth : 210,
						width : 250,
						margin : '0 0 0 15',
						hidden : true,
						inputValue : 1,
						uncheckedValue : 0
					}
				]
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Time Card SOW',
				allowBlank : false,
				name : 'timeCardSow',
				valueField : 'timeCardSow',
				displayField : 'timecardSOWDescription',
				queryMode : 'local',
				value : 'ANY',
				listConfig : {
					minWidth : 500
				},
				bind : {
					store : '{timecardSOWComboList}'
				},
				maxWidth : 500
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Producers Week SOW',
				name : 'producersWeekSow',
				valueField : 'producersWeekSow',
				displayField : 'producersWeekSOWDesc',
				reference : 'cmbProducersWeekSow',
				queryMode : 'local',
				value : 'ANY',
				listConfig : {
					minWidth : 500
				},
				bind : {
					store : '{producersWeekSOWComboList}'
				},
				maxWidth : 500,
				listeners : {
					change : 'onProducersWeekSow'
				}
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 160,
					width : '50%'
				},
				items : [{
					xtype : 'datefield',
					fieldLabel : 'Default Producers Wk',
					name : 'startOfProducersWeek',
					reference : 'dfStartOfProducersWeek',
					format : Helper.getDefaultDateFormat(),
					maxWidth : 300
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					allowBlank : false,
					fieldLabel : 'Premium OT',
					name : 'ignorePremiumOt',
					valueField : 'premiumOT',
					displayField : 'premiumOTDesc',
					queryMode : 'local',
					margin : '0 0 0 20',
					bind : {
						store : '{premiumOTComboList}'
					},
					listConfig : {
						minWidth : 300
					},
					flex : 1,
					value : 2,
					labelWidth : 80,
					maxWidth : 300
				}]
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Billing Pool',
				name : 'clientBillingPoolId',
				valueField : 'clientBillingPoolId',
				displayField : 'poolName',
				queryMode : 'local',
				bind : {
					store : '{clientBillingPoolComboList}'
				},
				maxWidth : 500
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Product Line',
				name : 'productLineId',
				allowBlank : false,
				valueField : 'productLineId',
				displayField : 'productLine',
				queryMode : 'local',
				bind : {
					store : '{productLineComboList}'
				},
				maxWidth : 500
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Wc Group',
				name : 'wcGroupId',
				valueField : 'wcGroupId',
				displayField : 'wcGroup',
				queryMode : 'local',
				listConfig : {
					minWidth : 500
				},
				bind : {
					store : '{wcGroupComboList}'
				},
				maxWidth : 500
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Check Stub Detail',
				name : 'checkStubDetail',
				valueField : 'checkStubId',
				displayField : 'checkStubType',
				queryMode : 'local',
				bind : {
					store : '{checkSubDetailComboList}'
				},
				maxWidth : 500
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 160,
					width : '33%'
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'Force SUI on Res',
					name : 'isForceSuiOnRes',
					inputValue : 1,
					uncheckedValue : 0,
					maxWidth : 190
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Force WC on Res',
					name : 'isForceWcOnRes',
					inputValue : 1,
					uncheckedValue : 0,
					margin : '0 0 0 10',
					labelWidth : 115,
					maxWidth : 140
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Credit Terms',
					allowBlank : false,
					name : 'creditTerms',
					valueField : 'value',
					displayField : 'description',
					queryMode : 'local',
					margin : '0 0 0 5',
					listConfig : {
						minWidth : 500
					},
					bind : {
						store : '{creditTermsComboList}'
					},
					width : '40%',
					labelWidth : 120,
					maxWidth : 320
				}]
			}, {
				xtype : 'container',
				layout : 'hbox',
				defaults : {
					labelWidth : 160,
					width : '33%'
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'No Billing Cutoffs',
					name : 'isNoBillingCutoffs',
					inputValue : 1,
					uncheckedValue : 0,
					maxWidth : 190
				}, {
					xtype : 'checkbox',
					fieldLabel : "Don't Bill FUTA CR",
					name : 'isNoBillFutaCr',
					inputValue : 1,
					uncheckedValue : 0,
					margin : '0 0 0 10',
					labelWidth : 115,
					maxWidth : 140
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Credit Limit',
					name : 'creditLimit',
					margin : '0 0 0 5',
					decimalPrecision : 2,
					maxValue : 9999999,
					margin : '0 0 0 5',
					width : '40%',
					labelWidth : 120,
					maxWidth : 320
				}]
			}, {
				xtype : 'container',
				layout : 'hbox',
				defaults : {
					labelWidth : 160,
					inputValue : 1,
					uncheckedValue : 0,
					width : '30%'
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'Allow Employee Punches',
					name : 'isAllowEmployeePunch',
					maxWidth : 190
				}, {
					xtype : 'checkbox',
					fieldLabel : "Force No Fringe Calc",
					name : 'isForceNoFringeCalc',
					margin : '0 0 0 10',
					labelWidth : 115,
					maxWidth : 140
				}, {
					xtype : 'checkbox',
					fieldLabel : "Wage Base Per Client",
					name : 'wageBasePerClient',
					margin : '0 0 0 5',
					labelWidth : 120,
					maxWidth : 320
				}, {
					xtype : 'checkbox',
					fieldLabel : "AICP 401K",
					name : 'isAicp401k',
					margin : '0 0 0 5',
					labelWidth : 60,
					maxWidth : 100,
				}]
			}, {
				xtype : 'container',
				layout : 'hbox',
				defaults : {
					labelWidth : 160,
					inputValue : 1,
					uncheckedValue : 0,
					width : '33%'
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : "Warn Negative Sick Time",
					name : 'isNegativeSickTimeWarning',
					reference : 'negativeSickTimeWarningChkBox',
					checked : true,
					maxWidth : 190
				}, {
					xtype : 'checkbox',
					fieldLabel : "Sick Time Accrual",
					reference : 'sickTimeAccrualField',
					name : 'isSickTimeAccrual',
					checked : true,
					margin : '0 0 0 10',
					labelWidth : 115,
					maxWidth : 140
				}, {
					xtype : 'checkbox',
					fieldLabel : "OT Across Projects",
					reference : 'OtAcrossProjectsField',
					name : 'isOtAcrossProjects',
					checked : false,
					margin : '0 0 0 7',
					labelWidth : 120,
					maxWidth : 300
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 160,
					width : '50%'
				},
				items : [{
					xtype : 'combo',
					fieldLabel : 'ProdCo Number',
					valueField : 'ccProdCo',
					displayField : 'ccProdCo',
					queryMode : 'local',
					bind : {
						store : '{ccProdNumberList}'
					},
					listeners : {
						change : 'onProdCoNumberSelect'
					},
					maxWidth : 250,
					listConfig : {
						minWidth : 100
					},
					reference : 'ccProdCoCombo',
					name : 'ccProdCo'
				}, {
					xtype : 'textfield',
					fieldLabel : "ProdCo Name",
					maxWidth : 300,
					margin : '0 0 0 70',
					flex : 1,
					labelWidth : 100,
					readOnly : true,
					reference : 'prodCoNameField',
					name : 'productionCompanyName'
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 160,
					width : '50%'
				},
				items : [{
					xtype : 'textfield',
					fieldLabel : "Producer Number",
					maxWidth : 250,
					readOnly : true,
					reference : 'producerNumberField',
					name : 'producerNumber'
				}, {
					xtype : 'textfield',
					fieldLabel : "Producer Name",
					maxWidth : 300,
					margin : '0 0 0 70',
					flex : 1,
					labelWidth : 100,
					readOnly : true,
					reference : 'producerNameField',
					name : 'producerName'
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 160,
					width : '50%'
				},
				items : [{
					xtype : 'textfield',
					fieldLabel : "Mj number",
					maxWidth : 250,
					readOnly : true,
					reference : 'majorClientNumberField',
					name : 'majorClientNumber'
				}, {
					xtype : 'textfield',
					fieldLabel : "Major Client Name",
					maxWidth : 300,
					margin : '0 0 0 70',
					flex : 1,
					labelWidth : 100,
					readOnly : true,
					reference : 'majorClientNameField',
					name : 'majorClientName'
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 160,
					width : '50%'
				},
				items : [{
					xtype : 'textfield',
					fieldLabel : "Org Type",
					maxWidth : 300,
					readOnly : true,
					reference : 'orgTypeField',
					name : 'orgType'
				}, {
					xtype : 'textfield',
					fieldLabel : "Company ID",
					maxWidth : 250,
					margin : '0 0 0 20',
					flex : 1,
					labelWidth : 100,
					readOnly : true,
					reference : 'companyIdField',
					name : 'companyId'
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 160,
					width : '50%'
				},
				items : [{
					xtype : 'datefield',
					fieldLabel : 'Original Setup Date',
					maxWidth : 270,
					name : 'originalSetupDate'
				},{
					xtype : 'checkbox',
					labelWidth : 327,
					width : 340,
					labelAlign : 'right',
					fieldLabel : 'Use nondiscretionary paycodes for MP and OT rules',
					checked : true,
					name : 'isUseNondiscretionaryPaycodes',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'isUseNondiscretionaryPaycodes'
				}]
			},{
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 160,
					width : '50%'
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : "Auto Send Invoice",
					maxWidth : 200,
					readOnly : false,
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isAutoSendInvoice',
					reference : 'isAutoSendInvoice',
					listeners : {
					change : 'onAutoSendInvoiceCheck'
					}
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Auto Invoice Report Group',
					reference : 'autoInvoiceReportGroupId',
					name : 'autoInvoiceReportGroupId',
					allowBlank : true,
					valueField : 'autoInvoiceReportGroupId',
					displayField : 'reportGroupCode',
					queryMode : 'local',
					bind : {
						store : '{reportGroupComboList}'
					},
					maxWidth : 350,
					margin : '0 0 20 0',
					flex : 1,
					labelWidth : 175,
					readOnly : false
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				items : [{
					xtype: 'segmentedbutton',
					reference: 'clientTimeFormatToggle',
					name: 'isStandardTime',
					allowDepress: false,
					style: 'margin-top:5px;',
					defaults: {
						cls: 'seg-btn-toggle seg-btn-inactive'
					},
					items: [
						{
							text: 'Military Decimals',
							value: 0,
							pressed: true,
							cls: 'seg-btn-toggle seg-btn-active'
						},
						{
							text: 'Military Minutes',
							value: 1,
							cls: 'seg-btn-toggle seg-btn-inactive'
						}
					],
					listeners: {
						toggle: function(segBtn) {
							segBtn.items.each(function(item) {
								if (item.pressed) {
									item.addCls('seg-btn-active');
									item.removeCls('seg-btn-inactive');
								} else {
									item.addCls('seg-btn-inactive');
									item.removeCls('seg-btn-active');
								}
							});
						}
					}
				}]
			}]
		}]
	}]
});