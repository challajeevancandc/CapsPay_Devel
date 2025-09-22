/**
 * This is Batch Cover Sheet Form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.tax.mastertaxQuarterly.MastertaxForm',{
	extend : 'Ext.form.Panel',
	xtype : 'tax-mastertaxQuarterly-mastertaxForm',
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
                xtype: 'combo',
                fieldLabel: 'EOR',
                width: 150,
                bind : {
                    store : '{eorTypeList}'
                },
                valueField : 'eorType',
                displayField : 'eorTypeDesc',
                name : 'eorId'
            }, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				width: 120,
				labelStyle : 'visibility:hidden'
			}, {
                xtype: 'label',
                text: 'Server to Use:',
                margin: '0 5 0 0',
                value: serverEnv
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
                    xtype: 'radiogroup',
                    columns: 1,
                    vertical: true,
                    width: 150,
                    name : 'quarter',
                    items: [
                        { boxLabel: '1st Quarter', name: 'quarter', inputValue: '1' },
                        { boxLabel: '2nd Quarter', name: 'quarter', inputValue: '2', checked: true },
                        { boxLabel: '3rd Quarter', name: 'quarter', inputValue: '3' },
                        { boxLabel: '4th Quarter', name: 'quarter', inputValue: '4' },
                        { boxLabel: 'Custom', name: 'quarter', inputValue: 'custom' }
                    ]
                }, {
					xtype: 'datefield',
					fieldLabel: 'Check Start Date',
					labelWidth: 90,
					margin: '0 0 0 30',
					width: '30%',
					maxWidth: 200,
					format: 'Y-m-d',
					reference: 'txtCheckStartDate',
					name: 'checkStartDate',
					listeners: {
						keyup: function (field, e) {
							var val = field.getValue().replace(/\D/g, ''); // Remove all non-digit characters
							if (val.length >= 3) {
								val = val.substring(0, 2) + ':' + val.substring(2, 4);
							}
							field.setValue(val);
						},
					}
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
		xtype : 'radiogroup',
		reference : 'officeAbbreviation'
	}]
});