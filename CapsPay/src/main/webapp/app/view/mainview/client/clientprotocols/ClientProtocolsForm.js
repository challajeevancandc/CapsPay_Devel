/**
 * This is Client Rebates
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientprotocols.ClientProtocolsForm',{
	extend : 'Ext.form.Panel',
	xtype : 'client-clientprotocolsform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelWidth : 90,
		anchor : '100%',
		labelSeparator : ''
	},
	items : [{
		xtype : 'hiddenfield',
		fieldLabel : 'Client Protocol Id',
		reference : 'clientProtocolId',
		name : 'clientProtocolId'
	},  {
		xtype : 'hiddenfield',
		fieldLabel : 'UpdateCount',
		reference : 'updateCount',
		name : 'updateCount'
	}, {
		xtype : 'fieldset',
		title : 'Client Setup Protocol',
		reference : 'fieldSetClientSetupProtocol',
		collapsible : false,
		cls : 'garnishmentTab',
		items : [{
			xtype : 'container',
			layout : 'hbox',
			items : [{
				xtype : 'container',
				layout : 'vbox',
				layout : {
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 120
//					width: 300
				},
				items : [{
					xtype : 'textareafield',
					fieldLabel: 'Client Contact(s)',
					width : 350,
					maxLength : 500,
					height:30,
					vtype : 'alphaNemericWithSpecialChar',
					name : 'clientContacts',
					reference : 'clientContacts'
				}, {
					xtype : 'combobox',
					fieldLabel: 'Check Delivery',
					selectOnFocus : true,
					forceSelection : true,
					valueField : 'checkDelivery',
					displayField : 'checkDelivery',
					queryMode : 'local',
					bind : {
						store : '{checkDeliveryList}'
					},
					width : 250,
					name : 'checkDelivery',
					reference : 'checkDelivery'
				}, {
					xtype : 'textfield',
					fieldLabel: 'Other Delivery',
					width : 350,
					maxLength : 500,
					vtype : 'alphaNemericWithSpecialChar',
					name : 'otherCheckDelivery',
					reference : 'otherCheckDelivery'
				}, {
					xtype : 'combobox',
					fieldLabel: 'Invoice Delivery',
					selectOnFocus : true,
					forceSelection : true,
					valueField : 'invoiceDelivery',
					displayField : 'invoiceDelivery',
					queryMode : 'local',
					bind : {
						store : '{invoiceDeliveryList}'
					},
					width : 250,
					name : 'invoiceDelivery',
					reference : 'invoiceDelivery'
				}, {
					xtype : 'textfield',
					fieldLabel: 'Other Delivery',
					width : 350,
					maxLength : 500,
					vtype : 'alphaNemericWithSpecialChar',
					name : 'otherInvoiceDelivery',
					reference : 'otherInvoiceDelivery'
				}, {
					xtype : 'radiogroup',
					fieldLabel: 'Non-Union Only?',
					columns: 2,
					width: 230,
					vertical: true,
					items: [{				    	 
				    	 boxLabel: 'Yes',
				    	 name: 'isNonUnionOnly',
				    	 inputValue: '1'
				    }, {
				    	boxLabel: 'No',
				    	name: 'isNonUnionOnly',
				    	inputValue: '0'
				    }]
				}, {
					xtype : 'textareafield',
					fieldLabel: 'Signatory To',
					width : 350,
					maxLength : 500,
					height:30,
					vtype : 'alphaNemericWithSpecialChar',
					name : 'signatoryTo',
					reference : 'signatoryTo'
				}, {
					xtype : 'radiogroup',
					fieldLabel: 'Upload Files',
					columns: 2,
					width: 230,
					vertical: true,
					items: [{				    	 
				    	 boxLabel: 'Yes',
				    	 name: 'isUploadFiles',
				    	 inputValue: '1'
				    }, {
				    	boxLabel: 'No',
				    	name: 'isUploadFiles',
				    	inputValue: '0'
				    }]
				}, {
					xtype : 'textfield',
					fieldLabel: 'Upload File Type',
					width : 350,
					maxLength : 500,
					vtype : 'alphaNemericWithSpecialChar',
					name : 'uploadFileType',
					reference : 'uploadFileType'
				}]
			},{
				xtype : 'container',
				layout : 'vbox',
				layout : {
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					margin : '0 0 0 10',
					labelWidth : 100,
					width: 210
				},
				items : [{
					xtype : 'radiogroup',
					fieldLabel: 'Line Numbers? (Cost Codes)',
					columns: 2,
					vertical: true,
					items: [{				    	 
				    	 boxLabel: 'Yes',
				    	 name: 'isLineNumbers',
				    	 inputValue: '1'
				    }, {
				    	boxLabel: 'No',
				    	name: 'isLineNumbers',
				    	inputValue: '0'
				    }]
				}, {
					xtype : 'radiogroup',
					fieldLabel: 'Uses Interface?',
					margin : '10 0 0 10',
					columns: 2,
					vertical: true,
					items: [{				    	 
				    	 boxLabel: 'Yes',
				    	 name: 'isUsesInterface',
				    	 inputValue: '1'
				    }, {
				    	boxLabel: 'No',
				    	name: 'isUsesInterface',
				    	inputValue: '0'
				    }]
				}, {
					xtype : 'textfield',
					fieldLabel: 'Interface Format',
					width : 360,
					maxLength : 500,
					margin : '10 0 0 10',
					vtype : 'alphaNemericWithSpecialChar',
					name : 'interfaceFormat',
					reference : 'interfaceFormat'
				},
					/*{
					xtype : 'radiogroup',
					fieldLabel: 'Uses Software',
					margin : '5 0 0 10',
					width: 420,
					columns: 3,
					vertical: true,
					items: [{				    	 
				    	 boxLabel: 'CAPSPAY',
				    	 name: 'usesSoftware',
				    	 inputValue: '1'
				    }, {
				    	boxLabel: 'ETC',
				    	name: 'usesSoftware',
				    	inputValue: '2'
				    }, {
				    	boxLabel: 'BOTH',
				    	name: 'usesSoftware',
				    	inputValue: '3'
				    }]
				}, {
					xtype : 'radiogroup',
					fieldLabel: 'ETC Used For',
					margin : '5 0 0 10',
					width: 420,
					columns: 3,
					vertical: true,
					items: [{				    	 
				    	 boxLabel: 'TIMECARDS',
				    	 name: 'etcUsedFor',
				    	 inputValue: '1'
				    }, {
				    	boxLabel: 'ONBOARDING',
				    	name: 'etcUsedFor',
				    	inputValue: '2'
				    }, {
				    	boxLabel: 'BOTH',
				    	name: 'etcUsedFor',
				    	inputValue: '3'
				    }]
				},*/
					{
					xtype : 'radiogroup',
					fieldLabel: 'Set Work Week?',
					margin : '5 0 0 10',
					columns: 2,
					vertical: true,
					items: [{				    	 
				    	 boxLabel: 'Yes',
				    	 name: 'isSetWorkWeek',
				    	 inputValue: '1'
				    }, {
				    	boxLabel: 'No',
				    	name: 'isSetWorkWeek',
				    	inputValue: '0'
				    }]
				},
					{
						xtype: 'fieldset',
						layout: 'hbox',
						width: 360,
						height: 250,
						padding: '15',
						title: 'Uses Software',
						defaults: { margin: '0 10 10 0' },
						items: [
							{
								xtype: 'container',
								layout: 'vbox',
								defaults: { margin: '0 10 10 0' },
								items: [
									{
										xtype: 'displayfield',
										value: '',
										fieldStyle: 'font-weight:bold'
									},
									{
										xtype: 'displayfield',
										value: 'CAPSPAY Ext',
										fieldStyle: 'font-weight:bold'
									},
									{
										xtype: 'displayfield',
										value: 'ETC',
										fieldStyle: 'font-weight:bold'
									},
									{
										xtype: 'displayfield',
										value: 'FPS',
										fieldStyle: 'font-weight:bold'
									},
									{
										xtype: 'displayfield',
										value: 'TTCO',
										fieldStyle: 'font-weight:bold'
									}
								]
							},
							{
								xtype: 'container',
								layout: 'vbox',
								width: 100,
								defaults: { margin: '0 10 10 0' },
								items: [
									{
										xtype: 'displayfield',
										value: 'Timecards',
										fieldStyle: 'font-weight:bold; text-align:center;'
									},
									{
										xtype: 'checkbox',
										boxLabel: '',
										name: 'capsExtTimecards',
										inputValue: 1,
										uncheckedValue: 0
									},
									{
										xtype: 'checkbox',
										boxLabel: '',
										name: 'etcTimecards',
										inputValue: 1,
										uncheckedValue: 0
									},
									{
										xtype: 'checkbox',
										boxLabel: '',
										name: 'fpsTimecards',
										inputValue: 1,
										uncheckedValue: 0
									},
									{
										xtype: 'checkbox',
										boxLabel: '',
										name: 'ttcoTimecards',
										inputValue: 1,
										uncheckedValue: 0
									}
								]
							},
							{
								xtype: 'container',
								layout: 'vbox',
								width: 100,
								defaults: { margin: '0 0 10 0' },
								items: [
									{
										xtype: 'displayfield',
										value: 'Onboarding',
										fieldStyle: 'font-weight:bold; text-align:center;'
									},
									{
										xtype: 'checkbox',
										boxLabel: '',
										name: 'capsExtOnboarding',
										disabled: true,
									},
									{
										xtype: 'checkbox',
										boxLabel: '',
										name: 'etcOnboarding',
										inputValue: 1,
										uncheckedValue: 0
									},
									{
										xtype: 'checkbox',
										boxLabel: '',
										name: 'fpsOnboarding',
										inputValue: 1,
										uncheckedValue: 0
									},
									{
										xtype: 'checkbox',
										boxLabel: '',
										name: 'ttcoOnboarding',
										inputValue: 1,
										uncheckedValue: 0
									}
								]
							}
						]
					}, {
						xtype : 'textfield',
						fieldLabel: 'Work Week Is',
						width : 360,
						maxLength : 500,
						margin : '5 0 0 10',
						vtype : 'alphaNemericWithSpecialChar',
						name : 'workWeek',
						reference : 'workWeek'
					}]
			}, {
				xtype : 'container',
				layout : 'vbox',
				margin: '0 0 0 50',
				layout : {
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 140
				},
				items : [{
					xtype : 'textfield',
					fieldLabel: 'EGNYTE Folder Name',
					width : 350,
					maxLength : 500,
					vtype : 'alphaNemericWithSpecialChar',
					name : 'egnyteFolderName',
					reference : 'egnyteFolderName'
				}, {
					xtype : 'textfield',
					fieldLabel: 'Client Terms',
					width : 350,
					maxLength : 500,
					margin : '15 0 0 0',
					vtype : 'alphaNemericWithSpecialChar',
					name : 'clientTerms',
					reference : 'clientTerms'
				}, {
					xtype : 'customnumberfield',
					fieldLabel: 'Initial COD Email Notification',
					value : 72,
					width : 200,
					maxLength : 500,
					minValue : 0,
					decimalPrecision : 0,
					margin : '15 0 0 0',
					name : 'frFirstFollowUpHours',
					reference : 'frFirstFollowUpHours'
				}, {
					xtype : 'customnumberfield',
					fieldLabel: 'Subsequent COD Email Notification',
					value : 48,
					width : 200,
					maxLength : 500,
					minValue : 0,
					decimalPrecision : 0,
					margin : '15 0 0 0',
					name : 'frFollowUpHours',
					reference : 'frFollowUpHours'
					
				},{
					xtype : 'textarea',
					fieldLabel: 'Client Services Notes',
					width : 350,
					maxLength : 1000,
					height:160,
					margin : '20 0 0 0',
					vtype : 'alphaNemericWithSpecialChar', 
					name : 'clientServicesNotes'
				}]
			}]
		}, {
			xtype : 'textarea',
			fieldLabel: 'Client Setup Notes',
			labelWidth : 120,
			maxWidth : 720,
			maxLength : 1000,
			height:30,
			vtype : 'alphaNemericWithSpecialChar', 
			name : 'clientSetupNotes'
		}]
	},
	
	
	//Processing Protocol
	{
		xtype : 'fieldset',
		title : 'Processing Protocol',
		reference : 'fieldSetProcessingProtocol',
		collapsible : false,
		cls : 'garnishmentTab',
		items : [{
			xtype : 'container',
			layout : 'hbox',
			items : [{
				xtype : 'container',
				layout : 'vbox',
				defaults : {
					xtype : 'radiogroup',
					margin : '10 0 0 0',
					labelWidth : 180,
					width: 300
				},
				items : [{
					fieldLabel: 'Accepts Non-Union Guarantees?',
					columns: 2,
					vertical: true,
					items: [{				    	 
				    	 boxLabel: 'Yes',
				    	 name: 'isAcceptsNonUnionGuarantees',
				    	 inputValue: '1'
				    }, {
				    	boxLabel: 'No',
				    	name: 'isAcceptsNonUnionGuarantees',
				    	inputValue: '0'
				    }]
				}, {
					fieldLabel: 'Round to the Penny?',
					columns: 2,
					vertical: true,
					items: [{				    	 
				    	 boxLabel: 'Yes',
				    	 name: 'isRoundToThePenny',
				    	 inputValue: '1'
				    }, {
				    	boxLabel: 'No',
				    	name: 'isRoundToThePenny',
				    	inputValue: '0'
				    }]
				}, {
					xtype : 'textfield',
					fieldLabel: 'Regular Payroll Release Date',
					width : 350,
					maxLength : 500,
					name : 'regularPayrollReleaseDate',
					reference : 'regularPayrollReleaseDate'						
//						width : 350,
				}]
			}, {
				xtype : 'textarea',
				fieldLabel: 'Additional Processing Protocol',
				margin : '0 0 0 15',
				labelAlign : 'top',
				width : 850,
				maxLength : 2000,
				height:100,
				vtype : 'alphaNemericWithSpecialChar', 
				name : 'additionalProcessingProtocol'
			}]
		}, {
			xtype : 'textarea',
			fieldLabel: 'Questions are sent to',
			labelWidth : 120,
			margin : '10 0 0 0',
			maxWidth : 700,
			maxLength : 500,
			height:30,
			vtype : 'alphaNemericWithSpecialChar', 
			name : 'questionsSentTo'
		}, {
			xtype : 'textarea',
			fieldLabel: 'Audit is sent to',
			labelWidth : 120,
			margin : '10 0 0 0',
			maxWidth : 700,
			maxLength : 500,
			height:30,
			vtype : 'alphaNemericWithSpecialChar', 
			name : 'auditIsSentTo'
		}, {
			xtype : 'textarea',
			fieldLabel: 'Final Approval is from',
			labelWidth : 120,
			margin : '10 0 0 0',
			maxWidth : 700,
			maxLength : 500,
			height:30,
			vtype : 'alphaNemericWithSpecialChar', 
			name : 'findApprovalIsFrom'
		}, {
			xtype : 'textarea',
			fieldLabel: 'Invoice is sent to',
			labelWidth : 120,
			margin : '10 0 0 0',
			maxWidth : 700,
			maxLength : 500,
			height:30,
			vtype : 'alphaNemericWithSpecialChar', 
			name : 'invoiceIsSentTo'
		}, {
			xtype : 'textarea',
			fieldLabel: 'Clerks',
			labelWidth : 120,
			margin : '10 0 0 0',
			maxWidth : 700,
			maxLength : 1000,
			height:30,
			vtype : 'alphaNemericWithSpecialChar', 
			name : 'clerks'
		}, {
			xtype : 'textarea',
			fieldLabel: 'Coordinators',
			labelWidth : 120,
			margin : '10 0 0 0',
			maxWidth : 700,
			maxLength : 1000,
			height:30,
			vtype : 'alphaNemericWithSpecialChar', 
			name : 'coordinators'
		}, {
			xtype : 'textarea',
			fieldLabel: 'Duplicate Checking For All',
			labelWidth : 120,
			margin : '10 0 0 0',
			maxWidth : 700,
			maxLength : 1000,
			height:30,
			vtype : 'alphaNemericWithSpecialChar', 
			name : 'duplicateCheckingForAll'
		}, {
			xtype : 'textarea',
			fieldLabel: 'Notes',
			labelWidth : 120,
			margin : '10 0 0 0',
			maxWidth : 700,
			maxLength : 1000,
			height:30,
			vtype : 'alphaNemericWithSpecialChar', 
			name : 'notesProcessing'
		}]
	},
	
	//Invoice Protocol
	{
		xtype : 'fieldset',
		title : 'Invoicing Protocol',
		reference : 'fieldSetInvoiceProtocol',
		collapsible : false,
		cls : 'garnishmentTab',
		items : [{
			xtype : 'textarea',
			maxWidth : 1200,
			maxLength : 1000,
			height:100,
			vtype : 'alphaNemericWithSpecialChar', 
			name : 'invoiceProtocol'
		}]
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