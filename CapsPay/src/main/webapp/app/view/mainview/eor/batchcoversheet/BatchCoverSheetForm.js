/**
 * This is Batch Cover Sheet Form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.batchcoversheet.BatchCoverSheetForm',{
	extend : 'Ext.form.Panel',
	xtype : 'eor-batchcoversheetform',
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
		xtype : 'fieldset',
		style: 'border: 1px solid;',
		width : 760,
		collapsible : false,
		items : [{
			xtype : 'container',
			layout : 'hbox',
			defaults : {
				labelWidth : 120,
				labelAlign : 'top',
				xtype : 'textfield',
			    labelStyle: 'font-weight: bold;font-size: 13px;',
				width: 150,
				readOnly : true
			},
			items : [{
				fieldLabel: 'CAPSPAY BATCH #',
				name : 'batchId',
				reference : 'batchId'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				width: 120,
				labelStyle : 'visibility:hidden'
			}, {
				fieldLabel: 'WORK START DATE',
				margin : '0 0 0 10',
				name : 'workStartDate',
				reference : 'workStartDate'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				width: 100,
				labelStyle : 'visibility:hidden'
			}, {
				fieldLabel: 'CUSTOMER #',
				margin : '0 0 0 10',
				width: 180,
				name : 'amCustomerNum',
				reference : 'amCustomerNum'
			}]
		}, {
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
					labelWidth : 150,
					width: 350,
					xtype : 'textfield',
					margin : '5 0 0 0',
					readOnly : true
				},
				items : [{
					fieldLabel: 'COORDINATOR',
					name : 'clientCoordinatorName',
					reference : 'clientCoordinatorName',
					labelStyle: 'font-weight: bold;'
				}, {
					fieldLabel: 'CLIENT NAME',
					name : 'clientName',
					reference : 'clientName'
				}, {
					fieldLabel: 'JOB NAME',
					name : 'projectName',
					reference : 'projectName'
				}, {
					fieldLabel: 'CLIENT JOB #',
					name : 'jobNumber',
					reference : 'jobNumber'
				}, {
					fieldLabel: 'INVOICING OFFICE',
					name : 'officeName',
					reference : 'officeName'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden'
				}, {
					fieldLabel: 'PROJECT TYPE',
					name : 'projectType',
					reference : 'projectType'
				},  {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden'
				}, {
					fieldLabel: 'CITY',
					name : 'city',
					reference : 'city'
				}, {
					fieldLabel: 'STATE',
					name : 'state',
					reference : 'state'
				}]
			},{
				xtype : 'container',
				layout : 'vbox',
				layout : {
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					margin : '0 0 0 15',
					labelWidth : 170,
					width: 355,
					readOnly : true
				},
				items : [{
					xtype : 'textfield',
					margin : '5 0 0 15',
					fieldLabel: 'CREDIT TERMS',
					name : 'creditTerms',
					reference : 'creditTerms',
					labelStyle: 'font-weight: bold;'
				}, {
					xtype : 'textfield',
					fieldLabel: 'BATCH SETUP BY',
					margin : '5 0 0 15',
					name : 'createdUser',
					reference : 'createdUser'
				}, {
					xtype : 'textfield',
					fieldLabel: 'RECEIVED DATE/TIME',
					margin : '5 0 0 15',
					name : 'arrivalDate',
					reference : 'arrivalDate'
				}, {
					xtype : 'textfield',
					fieldLabel: 'DUE DATE',
					margin : '5 0 0 15',
					name : 'dueDate',
					reference : 'dueDate',
					labelStyle: 'font-weight: bold;'
				},  {
					xtype : 'radiogroup',
					fieldLabel: 'EXTERNAL',
					reference : 'payrollSource',
					margin : '5 0 0 15',
					width: 370,
					columns: 2,
					vertical: true,
					items: [{				    	 
				    	 boxLabel: 'CAPS Pay',
				    	 name: 'payrollSource',
				    	 inputValue: 'CAPSPAY'
				    }, {
				    	boxLabel: 'Non-External',
				    	name: 'payrollSource',
				    	inputValue: 'NON-EXTERNAL'
				    }, {
				    	boxLabel: 'ETC',
				    	name: 'payrollSource',
				    	inputValue: 'ETC'
				    }]
				}, {
					xtype : 'container',
					layout : 'hbox',
					defaults : {
						margin : '15 0 0 0',
						labelWidth : 170,
						width: 265,
						readOnly : true
					},
					items : [{
						xtype : 'textfield',
						fieldLabel: 'EOR',
						name : 'masterfiledUpdatedUser',
						reference : 'masterfiledUpdatedUser'
					},{
						xtype : 'displayfield',
						fieldLabel: 'CORP#',
						labelWidth : 40,
						margin : '15 0 0 10',
						width: 70,
						name : 'numberOfCorp',
						reference : 'numberOfCorp'
					}]
				}, {
					xtype : 'container',
					layout : 'hbox',
					defaults : {
						margin : '5 0 0 0',
						labelWidth : 170,
						width: 265,
						readOnly : true
					},
					items : [{
						xtype : 'textfield',
						fieldLabel: 'INPUT/CHECKED',
						name : 'keyedUpdatedUser',
						reference : 'keyedUpdatedUser'
					},{
						xtype : 'displayfield',
						fieldLabel: 'TC #',
						labelWidth : 40,
						margin : '5 0 0 10',
						width: 70,
						name : 'numberOfTimecards',
						reference : 'numberOfTimecards'
					}]
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden'
				}, {
					xtype : 'textfield',
					fieldLabel: 'QA AUDIT',
					margin : '7 0 0 15',
					name : 'qcqaUpdatedUser',
					reference : 'qcqaUpdatedUser'
				}, {
					xtype : 'textfield',
					fieldLabel: 'DUPLICATE CHECK',
					name : 'duplicateCheck',
					reference : 'duplicateCheck',
					margin : '5 0 0 15'					
				}]
			}]
		}]
	}, {
		xtype : 'fieldset',
		collapsible : false,
		style: 'border: 1px solid;',
		width : 760,
		items : [{
			xtype : 'container',
			layout : 'vbox',
			defaults : {
				labelWidth : 150,
				width: 720,
				labelStyle: 'font-weight: bold;',
				readOnly : true
			},
			items : [{
				xtype : 'textareafield',
				fieldLabel: 'CLIENT CONTACTS',
				name : 'clientContacts',
				reference : 'clientContacts'
			}, {
				xtype : 'textfield',
				fieldLabel: 'PSU INFO',
				name : 'psuInfo',
				reference : 'psuInfo'
			}, {
				xtype : 'container',
				layout : 'hbox',
				defaults : {
					xtype : 'radiogroup',
					width: 350,
					labelStyle: 'font-weight: bold;'
				},
				items : [{
					fieldLabel: 'CHECK DELIVERY',
					reference : 'checkDelivery',
					labelWidth : 150,
					columns: 2,
					vertical: true,
					items: [{				    	 
				    	 boxLabel: 'FEDEX',
				    	 name: 'checkDelivery',
				    	 inputValue: 'FEDEX'
				    }, {
				    	boxLabel: 'PICK-UP',
				    	name: 'checkDelivery',
				    	inputValue: 'PICK UP'
				    }, {
				    	boxLabel: 'MAIL',
				    	name: 'checkDelivery',
				    	inputValue: 'MAIL'
				    }, {
				    	boxLabel: 'OTHER',
				    	name: 'checkDelivery',
				    	inputValue: 'OTHER'
				    }]
				}, {
					fieldLabel: 'INVOICE DELIVERY',
					reference : 'invoiceDelivery',
					labelWidth : 170,
					margin : '0 0 0 15',
					columns: 2,
					vertical: true,
					items: [{				    	 
				    	 boxLabel: 'EMAIL',
				    	 name: 'invoiceDelivery',
				    	 inputValue: 'EMAIL'
				    }, {
				    	boxLabel: 'FEDEX',
				    	name: 'invoiceDelivery',
				    	inputValue: 'FEDEX'
				    },{
				    	boxLabel: 'STUDIO+',
				    	name: 'invoiceDelivery',
				    	inputValue: 'STUDIO+'
				    }, {
				    	boxLabel: 'EGNYTE',
				    	name: 'invoiceDelivery',
				    	inputValue: 'EGNYTE'
				    },  {
				    	boxLabel: 'OTHER',
				    	name: 'invoiceDelivery',
				    	inputValue: 'OTHER'
				    }]
				}]
			}]
		}]
	}, {
		xtype : 'fieldset',
		title : 'CLIENT SETUP PROTOCOL',
		style: 'border: 1px solid;',
		width : 760,
		collapsible : false,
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
					xtype : 'radiogroup',
					labelWidth : 150,
					width: 300,
					labelStyle: 'font-weight: bold;'
				},
				items : [{
					fieldLabel: 'NON-UNION ONLY?',
					columns: 2,
					vertical: true,
					reference : 'isNonUnionOnly',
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
					fieldLabel: 'UPLOAD FILES?',
					columns: 2,
					vertical: true,
					reference : 'isUploadFiles',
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
					fieldLabel: 'LINE NUMBERS?',
					columns: 2,
					vertical: true,
					reference : 'isLineNumbers',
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
					fieldLabel: 'USES SOFTWARE',
					columns: 2,
					width: 305,
					hidden : true,
					vertical: true,
					reference : 'usesSoftware',
					items: [{
				    	 boxLabel: 'ETC',
				    	 name: 'usesSoftware',
				    	 inputValue: '2'
				    }, {
				    	boxLabel: 'BOTH',
				    	name: 'usesSoftware',
				    	inputValue: '3'
				    }, {
				    	boxLabel: 'CAPSPAY',
				    	name: 'usesSoftware',
				    	inputValue: '1'
				    }]
				}, {
					fieldLabel: 'TIMECARDS VIA',
					xtype : 'displayfield',
					columns: 2,
					width: 305,
					vertical: true,
					name : 'timecardsVia',
					reference : 'timecardsVia',
				}, {
					fieldLabel: 'ONBOARDS VIA',
					xtype : 'displayfield',
					columns: 2,
					width: 305,
					vertical: true,
					name : 'onboardingVia',
					reference : 'onboardingVia',
				}]
			}, {
				xtype : 'container',
				layout : 'vbox',
				layout : {
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 100,
					labelStyle: 'font-weight: bold;',
					width : 400,
					readOnly : true
				},
				items : [{
					xtype : 'textfield',
					fieldLabel: 'SIGNATORY TO',
					maxLength : 500,
					margin : '0 0 0 20',
					vtype : 'alphaNemericWithSpecialChar',
					name : 'signatoryTo',
					reference : 'signatoryTo'
				}, {
					xtype : 'textfield',
					fieldLabel: 'UPLOAD FILES',
					maxLength : 500,
					margin : '5 0 0 20',
					vtype : 'alphaNemericWithSpecialChar',
					name : 'uploadFileType',
					reference : 'uploadFileType'
				}, {
					xtype : 'textareafield',
					maxLength : 1000,
					margin : '5 0 0 20',
					vtype : 'alphaNemericWithSpecialChar',
					name : 'clientSetupNotes',
					reference : 'clientSetupNotes'
				}]
			}]
		}]
	}, {
		xtype : 'fieldset',
		title : 'PROCESSING PROTOCOL',
		style: 'border: 1px solid;',
		width : 760,
		collapsible : false,
		items : [{
			xtype : 'container',
			layout : 'vbox',
			layout : {
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				xtype : 'textarea',
				labelWidth : 150,
				labelStyle: 'font-weight: bold;',
				width : 725,
				readOnly : true
			},
			items : [{
				xtype : 'radiogroup',
				fieldLabel: 'ACCEPTS NON-UNION GUARANTEES?',
				labelWidth : 220,
				width: 350,
				columns: 2,
				vertical: true,
				reference : 'isAcceptsNonUnionGuarantees',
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
				fieldLabel: 'QUESTIONS GO TO',
				maxLength : 500,
				vtype : 'alphaNemericWithSpecialChar', 
				name : 'questionsSentTo'
			}, {
				fieldLabel: 'AUDIT GOES TO',
				maxLength : 500,
				vtype : 'alphaNemericWithSpecialChar', 
				name : 'auditIsSentTo'
			}, {
				fieldLabel: 'FINAL APPROVAL BY',
				maxLength : 500,
				vtype : 'alphaNemericWithSpecialChar', 
				name : 'findApprovalIsFrom'
			}, {
				fieldLabel: 'INVOICES GO TO',
				maxLength : 500,
				vtype : 'alphaNemericWithSpecialChar', 
				name : 'invoiceIsSentTo'
			}]
		}, {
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
					xtype : 'textarea',
					labelWidth : 120,
					labelAlign : 'top',
					labelStyle: 'font-weight: bold;',
					width : 500,
					height : 150,
					readOnly : true
				},
				items : [{
					fieldLabel: 'CLERKS',
					maxLength : 1000,
					vtype : 'alphaNemericWithSpecialChar', 
					name : 'clerks'
				}, {
					fieldLabel: 'COORDINATORS',
					maxLength : 1000,
					vtype : 'alphaNemericWithSpecialChar', 
					name : 'coordinators'
				}]
			}, {
				xtype : 'container',
				layout : 'vbox',
				layout : {
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					xtype : 'textarea',
					labelWidth : 150,
					labelAlign : 'top',
					labelStyle: 'font-weight: bold;',
					width : 215,
					margin : '0 0 0 10',
					readOnly : true
				},
				items : [{
					fieldLabel: 'DUPLICATE CHECKING FOR ALL',
					maxLength : 1000,
					height : 205,
					vtype : 'alphaNemericWithSpecialChar', 
					name : 'duplicateCheckingForAll'
				}, {
					fieldLabel: 'NOTES',
					maxLength : 1000,
					height : 30,
					vtype : 'alphaNemericWithSpecialChar', 
					name : 'notesProcessing'
				}]
			}]
		}]
	}, {
		xtype : 'fieldset',
		style: 'border: 1px solid;',
		width : 760,
		collapsible : false,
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
					labelWidth : 150,
					labelStyle: 'font-weight: bold;'
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel: 'QUESTIONS SENT',
					name : 'isQuestionsSent',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'isQuestionsSent'
				}, {
					xtype : 'textfield',
					fieldLabel: 'AUDIT SENT',
					width : 300,
					readOnly : true,
					name : 'auditSentUpdatedOn'
				}]
			}, {
				xtype : 'container',
				layout : 'vbox',
				layout : {
					align : 'stretch',
					pack : 'start'
				},
				items : [{
					xtype : 'textarea',
					width : 415,
					margin : '0 0 0 10',
					maxLength : 1000,
					height : 80,
					vtype : 'alphaNemericWithSpecialChar',
					readOnly : true,
					reference : 'coverSheetNotes',
					name : 'coverSheetNotes'
				}]
			}]
		}]
	}, {			
				xtype : 'radiogroup',				
				reference : 'officeAbbreviation'			
	}]
});