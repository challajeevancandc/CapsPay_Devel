/**
 * This is NonSymTax form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.system.nonsymmetrytax.NonSymTaxForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'nonsymtaxform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
//	defaults : {
//		xtype : 'customtextfield',
//		layout : 'anchor',
//		
//	},
	items: [
	        //1st column
	        {
	            xtype: 'fieldcontainer',
	            layout: {
	                type: 'hbox',
//	                align: 'stretchmax'
	            },
	            items: [
	                {
	                    xtype: 'combobox',
//	                    flex: 1,
	                    width: 400,
	                    labelWidth:130,
	                    fieldLabel: 'Tax Type'
	                },
	                {
	                	xtype:'tbspacer',
	                	width:10
	                },
	                {
	                    xtype: 'combobox',
//	                    flex: 1,
	                    width: 400,
	                    labelWidth:130,
	                    fieldLabel: 'Tax Type to Replace'
	                }
	            ]
	        },
	      //1st column ends
	      //2nd column
	        {
	            xtype: 'fieldcontainer',
	            layout: {
	                type: 'hbox',
	                align: 'stretchmax'
	            },
	            items: [
	                {
	                    xtype: 'fieldcontainer',
//	                    flex: 1,
	                    layout: {
	                        type: 'hbox',
	                        align: 'stretchmax'
	                    },
	                    items: [
	                        {
	                            xtype: 'checkboxfield',
	                            fieldLabel: 'Is Active',
	                            labelWidth:130,
	                        },
	                        {
	                            xtype: 'datefield',
	                            flex: 0.5,
	                            width: 230,
	                            fieldLabel: 'Effective Date'
	                        }
	                    ]
	                },
	                {
	                	xtype:'tbspacer',
	                	width:10
	                },
	                {
	                    xtype: 'checkboxfield',
//	                    flex: 1,
	                    labelWidth:150,
	                    fieldLabel: 'Replace Other Local Tax'
	                }
	            ]
	        },
	      //2nd column ends
	      //3rd column
	        {
	            xtype: 'fieldcontainer',
	            layout: {
	                type: 'hbox',
	                align: 'stretch'
	            },
	            items: [
	                {
	                    xtype: 'fieldcontainer',
	                    items: [
	                        {
	                            xtype: 'combobox',
	                            fieldLabel: 'EOR',
	                            labelWidth:130,
	                        },
	                        {
	                            xtype: 'combobox',
	                            width: 370,
	                            fieldLabel: 'Client',
	                            labelWidth:130,
	                        },
	                        {
	                            xtype: 'checkboxfield',
	                            fieldLabel: 'Is Client List Exempt',
	                            labelWidth:130
	                        }
	                    ]
	                },
	                {
	                	xtype:'tbspacer',
	                	width:10
	                },
	                {
	                    xtype: 'fieldcontainer',
	                    layout: {
	                        type: 'vbox',
	                        align: 'stretchmax',
	                        pack:'start'
	                    },
	                    items: [
	                        {
	                            xtype: 'displayfield'
	                        },
	                        {
	                            xtype: 'button',
	                            text: ''
	                        },
	                        {
	                            xtype: 'button',
	                            text: '',
	                            margin:'5 0 0 0'
	                        }
	                    ]
	                },
	                {
	                	xtype:'tbspacer',
	                	width:10
	                },
	                {
	                    xtype: 'fieldcontainer',
//	                    flex: 1,
	                    items: [
	                        {
	                            xtype: 'grid',
	                            width: 382,
	                            height:100,
	                            border:true,
	                            autoScroll:true,
	                            columns: [
	                                {
	                                    dataIndex: 'clientName',
	                                    text: 'Client List',
	                                    flex:1
	                                }
	                            ]
	                        }]
	                }
	            ]
	        }
	      //3rd column ends
	    ]
	
});