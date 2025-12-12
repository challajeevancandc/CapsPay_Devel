/**
 * This is Projects
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.projects.ProjectsForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm', 'CapsPay.view.common.CustomCombo'],
	xtype : 'client-projectsform',
	autoScroll : true,
	bodyPadding : 10,
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelWidth : 160,
		labelSeparator : '',
		anchor : '100%'
	},
	items : [
	/* hidden field value is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Project Id',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		name : 'projectId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Estimated Wrap Date',
		hidden : true,
		name : 'estimatedWrapDate'
	},
	/* end */
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'Project Name',
			selectOnFocus : true,
			validator: function(v) {
				var tn = v.length;
				var value = v.replace(/[^\x00-\x7F]/g, "");
				return (value.length === tn) ? true : "Project Name Contains non-ASCII Characters.";
			},
			width : '50%',
			maxWidth : 470,
			maxLength : 45,
			allowBlank : false,
			reference : 'txtProjectName',
			name : 'projectName'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Job Number',
			labelWidth : 90,
			maxLength : 20,
			maxWidth : 170,
			width : '20%',
			margin : '0 0 0 10',
			vtype : 'jobNumber',
			reference : 'txtJobNumber',
			name : 'jobNumber'
		},{
			fieldLabel: 'Created by:',
			xtype : 'displayfield',
			labelWidth : 80,
			maxWidth : 30,
			width : '10%',
			margin : '0 0 0 10',
			vertical: true,
			name : 'source',
			reference : 'source'
		}]
	},{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		maxWidth : '100%',
		items : [{
			xtype : 'customtextarea',
			fieldLabel : 'Description',
			maxWidth : 650,
			width : '100%',
			maxLength : 255,
			name : 'description'
		},{
			xtype      : 'radiogroup',
			fieldLabel : 'Tax Incentive Project',
			labelWidth : 130,
			blankText : 'You must select one either YES or NO',
            msgTarget : 'qtip',
			labelAlign : 'left',
			vertical   : true,
			maxWidth   : 250,
			width      : '20%',
			margin     : '50 0 0 10',
			reference  : 'isTaxIncentiveProject',
			items: [
				{ boxLabel: 'Yes', name : 'isTaxIncentiveProject', inputValue: 1 },
				{ boxLabel: 'No', name : 'isTaxIncentiveProject', inputValue: 0 }
			]
			}]
		},{
		xtype : 'container',
		layout : 'hbox',
		anchor : '100%',
		margin : '0 0 5 0',
		items : [{
			xtype : 'combo',
			fieldLabel : 'Project Type',
			width : '50%',
			maxWidth : 470,
			allowBlank : false,
			bind : {
				store : '{projectTypeList}'
			},
			listConfig : {
				minWidth : 300
			},
			valueField : 'contractTypeId',
			displayField : 'contractType',
			queryMode : 'local',
			selectOnFocus : true,
			forceSelection : true,
			reference : 'contractTypeCmb',
			name : 'contractTypeId',
			listeners : {
				change : 'onProjectTypeSelect'
			}
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Option To Waive MP',
			labelWidth : 120,
			maxWidth : 150,
			inputValue : 1,
			uncheckedValue : 0,
			width : '15%',
			margin : '0 0 0 10',
			reference : 'isOptionToWaiveMPCb',
			name : 'isOptionToWaiveMP'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'CFWT Exempt',
			labelWidth : 100,
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			width : '15%',
			margin : '0 0 0 20',
			name : 'isCFWTExempt'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Sick Time Accrual',
			labelWidth : 110,
			inputValue : 1,
			uncheckedValue : 0,
			checked : true,
			maxWidth : 110,
			width : '15%',
			margin : '0 0 0 20',
			reference : 'isSickTimeAccrualCb',
			name : 'isSickTimeAccrual'
		}]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		margin : '0 0 5 0',
		items : [{
			xtype : 'hiddenfield',
			fieldLabel : 'projectLocation Id 1',
			name : 'projectLocationId1'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'PL Update Count',
			name : 'projectLocationUpdateCount1'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Project Location 1',
			width : '40%',
			maxWidth : 350,
			valueField : 'locationId',
			displayField : 'locationName',
			queryMode : 'local',
			listConfig : {
				minWidth : 200
			},
			bind : {
				store : '{projectLocation1ComboList}'
			},
			reference : 'cmbLocationId1',
			name : 'locationId1',
			listeners : {
				select : 'onProjectLocation1Select'
			}
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Zip1 :',
			hideTrigger : true,
			labelWidth : 40,
			maxLength : 10,
			maxWidth : 110,
			width : '20%',
			decimalPrecision : 0,
			margin : '0 0 0 10',
			reference : 'cmbZip1',
			name : 'locationZip1'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'projectLocation Id 2',
			name : 'projectLocationId2'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'PL Update Count',
			name : 'projectLocationUpdateCount2'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Project Location 2',
			labelWidth : 120,
			width : '30%',
			margin : '0 0 0 10',
			maxWidth : 320,
			valueField : 'locationId',
			displayField : 'locationName',
			queryMode : 'local',
			listConfig : {
				minWidth : 200
			},
			bind : {
				store : '{projectLocation2ComboList}'
			},
			reference : 'cmbLocationId2',
			name : 'locationId2',
			listeners : {
				select : 'onProjectLocation2Select'
			}
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Zip2 :',
			hideTrigger : true,
			labelWidth : 40,
			maxLength : 10,
			maxWidth : 110,
			width : '20%',
			decimalPrecision : 0,
			margin : '0 0 0 10',
			reference : 'cmbZip2',
			name : 'locationZip2'
		}]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		items : [{
			xtype : 'hiddenfield',
			fieldLabel : 'projectLocation Id 3',
			name : 'projectLocationId3'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'PL Update Count',
			name : 'projectLocationUpdateCount3'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Project Location 3',
			width : '40%',
			maxWidth : 350,
			valueField : 'locationId',
			displayField : 'locationName',
			queryMode : 'local',
			listConfig : {
				minWidth : 200
			},
			bind : {
				store : '{projectLocation3ComboList}'
			},
			reference : 'cmbLocationId3',
			name : 'locationId3',
			listeners : {
				select : 'onProjectLocation3Select'
			}
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Zip3 :',
			hideTrigger : true,
			labelWidth : 40,
			maxLength : 10,
			maxWidth : 110,
			width : '20%',
			decimalPrecision : 0,
			margin : '0 0 0 10',
			reference : 'cmbZip3',
			name : 'locationZip3'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'projectLocation Id 4',
			name : 'projectLocationId4'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'PL Update Count',
			name : 'projectLocationUpdateCount4'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Project Location 4',
			labelWidth : 120,
			width : '30%',
			margin : '0 0 0 10',
			maxWidth : 320,
			valueField : 'locationId',
			displayField : 'locationName',
			queryMode : 'local',
			listConfig : {
				minWidth : 200
			},
			bind : {
				store : '{projectLocation4ComboList}'
			},
			reference : 'cmbLocationId4',
			name : 'locationId4',
			listeners : {
				select : 'onProjectLocation4Select'
			}
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Zip4 :',
			hideTrigger : true,
			labelWidth : 40,
			maxLength : 10,
			maxWidth : 110,
			width : '20%',
			decimalPrecision : 0,
			margin : '0 0 0 10',
			reference : 'cmbZip4',
			name : 'locationZip4'
		}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		anchor : '100%',
		margin : '0 0 5 0',
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'Project Coordinator Name',
			width : '50%',
			maxWidth : 470,
			maxLength : 310,
			name : 'contactName'
		}, {
			xtype : 'fieldcontainer',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '50%',
			hidden : true,
			reference : 'defaultOutInTimes',
			fieldLabel : 'Default In/Out times',
			layout : 'hbox',
			items : [{
				xtype : 'customnumberfield',
				maxWidth : 80,
				padding : '0 0 0 5',
				hideTrigger : true,
				decimalPrecision : 2,
				maxLength : 5,
				maxValue : 99,
				name : 'defaultTimeIn'
			}, {
				xtype : 'customnumberfield',
				maxWidth : 80,
				padding : '0 0 0 5',
				hideTrigger : true,
				decimalPrecision : 2,
				maxLength : 5,
				maxValue : 99,
				name : 'defaultTimeOut'
			}]
		}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		anchor : '100%',
		margin : '0 0 5 0',
		items : [{
			xtype : 'textfield',
			fieldLabel : 'Project Coordinator Email',
			width : '50%',
			maxWidth : 470,
			maxLength : 100,
			vtype : 'multipleMails',
			reference : 'txtContactEmail',
			name : 'contactEmail'
		}, {
			xtype: 'segmentedbutton',
			reference: 'projectTimeFormatToggle',
			name: 'isStandardTime',
			allowDepress: false,
			margin : '0 0 0 10',
			style: 'margin-top:-2px;',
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
		},{
			xtype : 'fieldcontainer',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '50%',
			hidden : true,
			reference : 'defaultMealOutIn',
			fieldLabel : 'Default Meal Out/In',
			layout : 'hbox',
			items : [{
				xtype : 'customnumberfield',
				maxWidth : 80,
				padding : '0 0 0 5',
				hideTrigger : true,
				decimalPrecision : 2,
				maxLength : 5,
				maxValue : 99,
				name : 'defaultTimeM1Out'
			}, {
				xtype : 'customnumberfield',
				maxWidth : 80,
				padding : '0 0 0 5',
				hideTrigger : true,
				decimalPrecision : 2,
				maxLength : 5,
				maxValue : 99,
				name : 'defaultTimeM1In'
			}]
		}]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'Project Coordinator Phone',
			width : '30%',
			maxWidth : 270,
			maxLength : 15,
			name : 'contactPhone'
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Project UserId',
			labelWidth : 90,
			maxWidth : 200,
			width : '35%',
			margin : '0 0 0 10',
			name : 'projectUserId'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Garnishment Work Week',
			width : '35%',
			labelWidth : 120,
			maxWidth : 250,
			value : '0',
			valueField : 'garnishmentWorkWeek',
			displayField : 'garnishmentWorkWeekDesc',
			queryMode : 'local',
			bind : {
				store : '{garnishmentWorkWeekComboList}'
			},
			reference : 'cmbGarnishmentWorkWeek',
			name : 'garnishmentWorkWeek'
		}]
	}, {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			items : [{
				xtype: 'datefield',
				fieldLabel: 'Project Start Date',
				width : '30%',
				maxWidth : 270,
				maxLength : 15,
				format: Helper.getDefaultDateFormat(),
				formatText: '',
				reference: 'projectStartDate',
				name: 'startDate'
			}, {
				xtype: 'datefield',
				fieldLabel: 'Project End Date',
				labelWidth: 120,
				width: '20%',
				maxWidth: 230,
				margin: '0 0 0 10',
				format: Helper.getDefaultDateFormat(),
				formatText: '',
				reference: 'projectEndDate',
				name: 'projectEndDate'
			}, {
				xtype : 'checkbox',
				fieldLabel : '111 LINE PRODUCER OT APPROVED',
				name : 'is111LineProducerOtApproved',
				reference : 'is111LineProducerOtApproved',
				labelWidth : 210,
				width : 250,
				margin : '0 0 0 15',
                inputValue : 1,
                uncheckedValue : 0
			}, {
				xtype : 'checkbox',
				fieldLabel : '111 MP APPROVED',
				name : 'is111MpApproved',
				labelWidth : 110,
				reference : 'is111MpApproved',
				inputValue : 1,
				uncheckedValue : 0,
				margin : '0 0 0 10'
			}
			]
		}, {
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			align : 'stretch',
			pack : 'start'
		},
		anchor : '100%',
		defaults : {
			labelAlign : 'top',
			labelSeparator : '',
			width : '9%',
			hidden : false
		},
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'Tk 1',
			hidden : true,
			reference : 'tk1',
			maxWidth : 150,
			maxLength : 20,
			name : 'defaultTK1Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk 2',
			hidden : true,
			reference : 'tk2',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'defaultTK2Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk 3',
			hidden : true,
			reference : 'tk3',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'defaultTK3Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk 4',
			hidden : true,
			reference : 'tk4',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'defaultTK4Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk 5',
			hidden : true,
			reference : 'tk5',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'defaultTK5Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk 6',
			hidden : true,
			reference : 'tk6',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'defaultTK6Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk 7',
			hidden : true,
			reference : 'tk7',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'defaultTK7Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk 8',
			hidden : true,
			reference : 'tk8',
			maxWidth : 150,
			maxLength : 20,
			name : 'defaultTK8Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk 9',
			hidden : true,
			reference : 'tk9',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'defaultTK9Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk 10',
			hidden : true,
			reference : 'tk10',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'defaultTK10Value'
		}]
	}, {
		xtype : 'form',
		border : false,
		reference : 'projectForm2',
		items : [{
			xtype : 'box',
			hidden : false,
			autoEl : {
				tag : 'hr'
			}
		}, {
			xtype : 'container',
			layout : 'hbox',
			anchor : '100%',
			margin : '0 0 5 0',
			items : [{
				xtype : 'checkbox',
				fieldLabel : 'Waive Mp',
				width : '30%',
				labelWidth : 140,
				inputValue : 1,
				uncheckedValue : 0,
				maxWidth : 250,
				reference : 'isWaiveMPCb',
				name : 'isWaiveMP',
				listeners : {
					change : 'isWaiveMPCheck'
				}
			}, {
				xtype : 'displayfield',
				fieldLabel : 'blank',
				width : '30%',
				labelWidth : 140,
				maxWidth : 250,
				hidden : true,
				cls : 'displayfieldCls',
				reference : 'hiddendisplay',
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Ignore Premium OT',
				labelWidth : 120,
				maxWidth : 120,
				inputValue : 1,
				uncheckedValue : 0,
				width : '20%',
				margin : '0 0 0 10',
				reference : 'isIgnorePremiumOTCb',
				name : 'isIgnorePremiumOT'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Force Zero Scale',
				labelWidth : 130,
				inputValue : 1,
				uncheckedValue : 0,
				maxWidth : 130,
				width : '25%',
				margin : '0 0 0 30',
				name : 'isForceZeroScale'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Use Costcode Mapping',
				labelWidth : 130,
				inputValue : 1,
				uncheckedValue : 0,
				maxWidth : 110,
				width : '20%',
				margin : '0 0 0 30',
				reference : 'isUseCostcodeMappingCb',
				name : 'isUseCostCodeMapping'
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				labelWidth : 130,
				maxWidth : 110,
				width : '10%',
				margin : '0 0 0 50',
			}, {
				xtype : 'checkbox',
				itemId : 'isWhiteListedInIPCPItemId',
				fieldLabel : 'Onboard to IPCP',
				labelWidth : 100,
				margin : '0 0 0 46',
				inputValue : 1,
				uncheckedValue : 0,
				maxWidth : 120,
				hidden : true,
				name : 'isWhiteListedInIPCP',
				reference : 'isOnboardedToIPCP',
				listeners : {
					change : 'onboardToIPCPChange'
				}
			}]
		}, {
			xtype : 'container',
			layout : 'hbox',
			anchor : '100%',
			margin : '0 0 5 0',
			items : [{
				xtype : 'checkbox',
				fieldLabel : 'Use French Hours',
				width : '30%',
				labelWidth : 140,
				inputValue : 1,
				uncheckedValue : 0,
				maxWidth : 250,
				name : 'isUseFrenchHours'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Allow Walking Meals',
				labelWidth : 120,
				maxWidth : 120,
				inputValue : 1,
				uncheckedValue : 0,
				checked : true,
				width : '20%',
				margin : '0 0 0 10',
				reference : 'isAllowWalkingMealsCb',
				name : 'isAllowWalkingMeals'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Allow Pay Below Scale',
				labelWidth : 130,
				inputValue : 1,
				uncheckedValue : 0,
				maxWidth : 130,
				width : '25%',
				margin : '0 0 0 30',
				name : 'isAllowPayBelowScale'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Travel at OT Prem Rate',
				labelWidth : 130,
				inputValue : 1,
				uncheckedValue : 0,
				maxWidth : 110,
				width : '20%',
				margin : '0 0 0 30',
				name : 'isTravelAtOTpremiumRate'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Uses Studio Plus',
				labelWidth : 130,
				margin : '0 0 0 50',
				inputValue : 1,
				uncheckedValue : 0,
				maxWidth : 250,
				name : 'isOnboardedToStudioPlus',
				reference : 'isOnboardedToStudioPlus',
				listeners : {
					change : 'onboardToStudioPlusChange'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				itemId : 'isAssessmentTypeItemId',
				fieldLabel : 'Assessment Type',
				labelWidth : 100,
				maxWidth : 250,
				margin : '0 0 0 20',
				emptyText : 'Select Type...',
				reference : 'isAssessmentType',
				valueField : 'assessmentTypeId',
				displayField : 'assessmentTypeDesc',
				queryMode : 'local',
				forceSelection : true,
				hidden : true,
				bind : {
					store : '{assessmentTypeList}'
				},
				name : 'ipcpAssessmentType'
			}]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				xtype : 'combo'
			},
			items : [{
				xtype : 'datefield',
				fieldLabel : 'Start Of Producers Wk',
				labelWidth : 140,
				width : '25%',
				maxWidth : 250,
				format : Helper.getDefaultDateFormat(),
				reference : 'txtStartOfProducersWeek',
				name : 'startOfProducersWeek'
			}, {
				fieldLabel : 'Tracking Key Set',
				selectOnFocus : true,
				labelWidth : 110,
				width : '30%',
				maxWidth : 300,
				margin : '0 0 0 10',
				valueField : 'trackingKeySetId',
				displayField : 'setName',
				queryMode : 'local',
				bind : {
					store : '{trackingKeySetComboList}'
				},
				reference : 'trackingKeySetIdCmb',
				name : 'trackingKeySetId',
				listeners : {
					select : 'onTrackingKeySetSelect'
				}
			}, {
				fieldLabel : 'Default Work Zone',
				selectOnFocus : true,
				labelWidth : 120,
				width : '30%',
				maxWidth : 300,
				margin : '0 0 0 10',
				valueField : 'workZone',
				displayField : 'workZoneDescription',
				queryMode : 'local',
				bind : {
					store : '{defaultWorkZoneComboList}'
				},
				reference : 'defaultWorkZoneCmb',
				name : 'defaultWorkZone'
			},{
				fieldLabel : 'Extras Project Type',
				selectOnFocus : true,
				labelWidth : 120,
				width : '30%',
				maxWidth : 300,
				margin : '0 0 0 10',
				valueField : 'extrasProjectTypeId',
				displayField : 'extrasProjectType',
				queryMode : 'local',
				bind : {
					store : '{extrasProjectTypeList}'
				},
				reference : 'extrasProjectTypeCmb',
				name : 'extrasProjectTypeId'
			}]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				xtype : 'combo'
			},
			items : [{
				fieldLabel : 'AM Dept',
				selectOnFocus : true,
				labelWidth : 140,
				width : '25%',
				maxWidth : 250,
				valueField : 'lookupId',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{amDepartmentList}'
				},
				reference : 'amDepartmentCmb',
				name : 'departmentId'
			}, {
				fieldLabel : 'Category',
				selectOnFocus : true,
				labelWidth : 110,
				width : '30%',
				maxWidth : 300,
				margin : '0 0 0 10',
				valueField : 'lookupId',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{projectCategoryList}'
				},
				reference : 'projectCategoryCmb',
				name : 'projectCategoryId'
			}, {
				fieldLabel : 'Cost Group',
				selectOnFocus : true,
				labelWidth : 120,
				width : '30%',
				maxWidth : 300,
				margin : '0 0 0 10',
				valueField : 'costGroupId',
				displayField : 'costGroup',
				queryMode : 'local',
				bind : {
					store : '{costGroupComboList}'
				},
				reference : 'costGroupCmb',
				name : 'costGroupId'
			},{
				xtype : 'checkbox',
				fieldLabel : 'Use nondiscretionary paycodes for MP and OT rules',
				labelWidth : 280,
				maxWidth : 220,
				inputValue : 1,
				uncheckedValue : 0,
				checked : true,
				width : '20%',
				margin : '0 0 0 10',
				reference : 'isUseNondiscretionaryPaycodes',
				name : 'isUseNondiscretionaryPaycodes'
			}]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				xtype : 'combo'
			},
			items : [{
				fieldLabel : 'Budget',
				selectOnFocus : true,
				labelWidth : 140,
				width : '25%',
				maxWidth : 250,
				valueField : 'lookupId',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{budgetList}'
				},
				listConfig : {
					minWidth : 150
				},
				reference : 'budgetTypeCmb',
				name : 'budgetTypeId'
			}, {
				fieldLabel : 'Hiring Location',
				selectOnFocus : true,
				labelWidth : 110,
				width : '30%',
				maxWidth : 300,
				margin : '0 0 0 10',
				valueField : 'hireLocationId',
				displayField : 'hireLocationName',
				queryMode : 'local',
				listConfig : {
					minWidth : 300
				},
				bind : {
					store : '{hireLocationList}'
				},
				reference : 'hireLocationCmb',
				name : 'hireLocationId'
			}, {
				fieldLabel : 'Project Special Rule',
				selectOnFocus : true,
				labelWidth : 120,
				width : '30%',
				maxWidth : 300,
				margin : '0 0 0 10',
				valueField : 'lookupId',
				displayField : 'value',
				queryMode : 'local',
				listConfig : {
					minWidth : 250
				},
				bind : {
					store : '{specialRuleList}'
				},
				reference : 'projectSpecialRuleCb',
				name : 'projectSpecialRuleId'
			},{
				xtype : 'checkbox',
				fieldLabel : 'Check per Timecard',
				inputValue : 1,
				uncheckedValue : 0,
				flex : 1,
				checked : true,
				width : '20%',
				margin : '0 0 0 10',
				name : 'isPaySheetPerTimecard',
				reference : 'isPaySheetPerTimecard'
			}]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				xtype : 'combo'
			},
			items : [{
				fieldLabel : 'Report Group',
				selectOnFocus : true,
				labelWidth : 140,
				width : '25%',
				maxWidth : 250,
				valueField : 'reportGroupId',
				displayField : 'reportGroupCode',
				queryMode : 'local',
				bind : {
					store : '{reportGroupComboList}'
				},
				reference : 'reportGroupIdCmb',
				name : 'reportGroupId'
			}, {
				fieldLabel : 'Billing Contact',
				selectOnFocus : true,
				labelWidth : 110,
				width : '30%',
				maxWidth : 300,
				margin : '0 0 0 10',
				valueField : 'clientBillingContactId',
				displayField : 'contactLast',
				queryMode : 'local',
				bind : {
					store : '{clientBillingContactComboList}'
				},
				reference : 'clientBillingContactCmb',
				name : 'clientBillingContactId'
			}, {
				fieldLabel : 'Disk Format',
				selectOnFocus : true,
				labelWidth : 120,
				width : '30%',
				maxWidth : 300,
				margin : '0 0 0 10',
				valueField : 'diskFormatId',
				displayField : 'diskFormat',
				queryMode : 'local',
				listConfig : {
					minWidth : 250
				},
				bind : {
					store : '{diskFormatComboList}'
				},
				reference : 'diskFormatIdCmb',
				name : 'diskFormatId'
			}]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [{
				xtype : 'numberfield',
				fieldLabel : 'Am Job Num',
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				labelWidth : 140,
				width : '25%',
				maxWidth : 250,
				maxLength : 8,
				maxValue : 9999999,
				allowDecimals : false,
				allowNegative : false,
				name : 'amJobNumber'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 110,
				width : '30%',
				maxWidth : 300,
				hidden : true,
				reference : 'creditTermsHiddenDsp',
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Credit Terms',
				labelWidth : 110,
				width : '30%',
				maxWidth : 300,
				margin : '0 0 0 10',
				valueField : 'value',
				displayField : 'description',
				queryMode : 'local',
				listConfig : {
					minWidth : 500
				},
				bind : {
					store : '{creditTermsList}'
				},
				reference : 'txtCreditTerms',
				name : 'creditTerms'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Product Line',
				labelWidth : 120,
				width : '30%',
				maxWidth : 300,
				margin : '0 0 0 10',
				valueField : 'productLineId',
				displayField : 'productLine',
				queryMode : 'local',
				bind : {
					store : '{productLineComboList}'
				},
				reference : 'productLineCmb',
				name : 'productLineId'
			}]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Wc Group',
				labelWidth : 140,
				width : '56%',
				maxWidth : 560,
				valueField : 'wcGroupId',
				displayField : 'wcGroup',
				queryMode : 'local',
				bind : {
					store : '{wcGroupComboList}'
				},
				reference : 'wcGroupCmb',
				name : 'wcGroupId'
			}, {
				fieldLabel : 'Default On-Prod',
				labelWidth : 120,
				margin : '0 0 0 10',
				width : '25%',
				maxWidth : 150,
				name : 'isDefaultOnProd'
			}, {
				fieldLabel : 'No Billing Cutoffs',
				labelWidth : 120,
				margin : '0 0 0 10',
				width : '25%',
				maxWidth : 150,
				reference : 'isNoBillingCutOffsCb',
				name : 'isNoBillingCutOffs'
			}]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [{
				xtype : 'datefield',
				fieldLabel : 'Principal Photo Start Date',
				labelWidth : 140,
				width : '25%',
				maxWidth : 250,
				format : Helper.getDefaultDateFormat(),
				name : 'principalPhotoStartDate'
			}, {
				xtype : 'combo',
				fieldLabel : 'Client/Production Job Number',
				selectOnFocus : true,
				labelWidth : 110,
				width : '30%',
				maxWidth : 300,
				margin : '0 0 0 10',
				valueField : 'clientProductionJobNumberId',
				displayField : 'productionJobNumberDescription',
				queryMode : 'local',
				bind : {
					store : '{clientProdJobNumberComboList}'
				},
				reference : 'clientProductionJobNumberCmb',
				name : 'clientProductionJobNumberId'
			}, {
				fieldLabel : 'Earning Type is Session',
				labelWidth : 120,
				margin : '0 0 0 10',
				width : '25%',
				maxWidth : 150,
				name : 'isSession'
			}, {
				fieldLabel : 'Active',
				labelWidth : 120,
				margin : '0 0 0 10',
				width : '25%',
				maxWidth : 150,
				checked : true,
				reference : 'isActiveRef',
				name : 'isActive'
			}]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			items : [{
				xtype : 'textfield',
				fieldLabel : 'Signatory Number',
				labelWidth : 140,
				width : '25%',
				maxWidth : 250,
				reference : 'txtSignatoryNumber',
				name : 'signatoryNumber'
			}, {
				xtype : 'button',
				iconCls : 'magnifier-icon',
				cls : 'searchButton',
				tooltip : 'Find Signatory',
				margin : '0 0 0 5',
				listeners : {
					click : 'onFindSignatoryBtnClick'
				}
			}, {
				xtype : 'textfield',
				fieldLabel : 'CC Project Number',
				labelWidth : 90,
				labelAlign : 'right',
				width : '25%',
				margin : '-3 0 0 4',
				maxWidth : 200,
				readOnly : true,
				name : 'ccProjectNumber'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'blank',
				width : '20%',
				maxWidth : 70,
				margin : '0 0 0 10',
				cls : 'displayfieldCls',
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Allow Special Characters for TK Values',
				labelWidth : 280,
				maxWidth : 220,
				inputValue : 1,
				uncheckedValue : 0,
				width : '20%',
				margin : '0 0 0 10',
				reference : 'isAllowSpecialCharacterTKValues',
				name : 'isAllowSpecialCharacterTKValues'
			}]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			items : [{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Pay Frequency',
				labelWidth : 140,
				maxWidth : 250,
				valueField : 'payFrequencyId',
				displayField : 'payFrequencyValue',
				queryMode : 'local',
				allowBlank : true,
				reference : 'taxFrequencyCombo',
				bind : {
					store : '{payFrequencyList}'
				},
				name : 'payFrequency',
				listeners : {
					select : 'onTaxFrequencysSelect'
				}
			},
			 {
				xtype : 'checkbox',
				fieldLabel : 'Exclude from WComp Validation',
				labelWidth : 280,
				maxWidth : 220,
				inputValue : 1,
				uncheckedValue : 0,
				width : '20%',
				margin : '0 0 0 10',
				reference : 'isExcludeFromWCompValidation',
				name : 'isExcludeFromWCompValidation'
			}]
		}, {
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [{
				xtype : 'displayfield',
				labelWidth : 140,
				fieldLabel : 'Last updated By'
			}, {
				xtype : 'tbspacer',
				width : 5
			}, {
				xtype : 'displayfield',
				name : 'userId'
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
			}, {
				xtype : 'displayfield',
				name : 'tenantId',
				reference : 'tenantId',
				hidden : true
			}]
		}]
	}]
});