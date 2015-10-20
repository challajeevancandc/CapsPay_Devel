/**
 * setup - Client Billing Pool form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.clientbillingpool.ClientBillingPoolForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm','Ext.ux.form.ItemSelector'],
	xtype : 'setup-clientbillingpoolform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelWidth : 100,
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'ClientBillingPool Id',
		hidden : true,
		labelWidth : 180,
		name : 'clientBillingPoolId',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		labelWidth : 180,
		name : 'updateCount',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Pool Name',
		allowBlank : false,
		labelWidth : 100,
		maxWidth : 300,
		name : 'poolName'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Description',
		maxWidth : 400,
		labelWidth : 100,
		anchor : '70%',
		name : 'description'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Is Active',
		maxWidth : 400,
		labelWidth : 100,
		anchor : '70%',
		inputValue : 1,
		uncheckedValue : 0,
		checked : true,
		name : 'isActive'
	},
	
	/*{
		xtype : 'container',
		anchor : '100%',
		maxHeight : 200,
		layout : {
			type : 'hbox',
			pack : 'start'
		},
		items : [ {
			xtype : 'grid',
			hideHeaders : true,
			enableColumnResize : false,
			title : 'Subscribed Clients',
			iconCls : 'app-icon',
			maxWidth : 350,
			height : 200,
			autoScroll : true,
			width : '40%',
			reference : 'subscribedClientListGrid',
			columns : [ {
				text : 'Client Name',
				flex : 1,
				dataIndex : 'clientName'
			} ],
			store : {
				fields : [{name : 'clientId',type : 'string'},{name : 'clientName',type : 'string'},{name : 'amCustomerNum',type : 'string'}],
				data : [{
					clientId : '1',clientName : 'test',amCustomerNum : '1'
				},{
					clientId : '2',clientName : 'test1',amCustomerNum : '2'
				},{
					clientId : '3',clientName : 'test2',amCustomerNum : '3'
				},{
					clientId : '4',clientName : 'test3',amCustomerNum : '4'
				}]
			}
			bind : {
				store : '{subscribedClientList}'
			}
		}, {
			xtype : 'panel',
			height : 200,
			cls : 'buttonVerticalAlign',
			border : false,
			items : [ {
				xtype : 'button',
				width : 30,
				margin : '0 0 0 10',
				iconCls : 'leftarrow-icon',
				handler : 'onSubscribedBtnClick'
			}, {
				xtype : 'button',
				width : 30,
				margin : '0 0 0 10',
				iconCls : 'rightarrow-icon',
				handler : 'onUnsubscribedBtnClick'
			} ]
		},

		{
			xtype : 'grid',
			hideHeaders : true,
			enableColumnResize : false,
			title : 'Unsubscribed Clients',
			iconCls : 'app-icon',
			maxWidth : 350,
			height : 200,
			autoScroll : true,
			margin : '0 0 0 10',
			width : '40%',
			reference : 'unsubscribedClientListGrid',
			columns : [ {
				text : 'ClientName',
				flex : 1,
				dataIndex : 'clientName'
			} ],
			store : {
				fields : [{name : 'clientId',type : 'string'},{name : 'clientName',type : 'string'},{name : 'amCustomerNum',type : 'string'}],
				data : [{
					clientId : '5',clientName : 'test4',amCustomerNum : '5'
				},{
					clientId : '6',clientName : 'test5',amCustomerNum : '6'
				},{
					clientId : '7',clientName : 'test6',amCustomerNum : '7'
				},{
					clientId : '8',clientName : 'test7',amCustomerNum : '8'
				}]
			}
			bind : {
				store : '{unsubscribedClientList}'
			}
		} ]
	},*/
	
	
	///item selector implementation
	
	{       xtype : 'form',
			border : false,
		   // title: 'ItemSelector Test',
	        width: 700,
	       // bodyPadding: 10,
	        height: 200,
	        layout: 'fit',
	        items:[{
	            xtype: 'itemselector',
	            submitValue : false,
	            //name: 'itemselector',
	            id : 'client-itemSelector',
	            reference : 'itemSelectorField',
	            border : false,
	            anchor: '100%',
	           // fieldLabel: 'ItemSelector',
	            imagePath: '../ux/images/',
	            store :{
			    	 fields: ['clientId','clientName'],
			    	 data: [[123,'One Hundred Twenty Three'],
		                    ['1', 'One'], ['2', 'Two'], ['3', 'Three'], ['4', 'Four'], ['5', 'Five'],
		                    ['6', 'Six'], ['7', 'Seven'], ['8', 'Eight'], ['9', 'Nine']]
			    },
	            displayField: 'clientName',
	            valueField: 'clientId',
	            //value: ['3', '4', '6'],
	            //allowBlank: false,
	            msgTarget: 'side',
	            fromTitle: 'Unsubscribed Clients',
	            toTitle: 'Subscribed Clients'
	        }]
		
		
		
		/*xtype : 'form',
		//anchor : '100%',
		width :  900,
		height : 200,
		maxHeight : 200,
		layout : {
			type : 'hbox',
			pack : 'start'
		},
		items : [
			{
			    xtype: 'itemselector',
			   // name: 'itemselector',
			    reference: 'itemselector-field',
			    anchor: '100%',
			    fieldLabel: 'ItemSelector',
			    imagePath: '../ux/images/',
			    //store: ds,
			    bind : {
					store : '{unsubscribedClientList}'
				},
			    store :{
			    	 fields: ['clientId','clientName'],
			    	 data: [[123,'One Hundred Twenty Three'],
		                    ['1', 'One'], ['2', 'Two'], ['3', 'Three'], ['4', 'Four'], ['5', 'Five'],
		                    ['6', 'Six'], ['7', 'Seven'], ['8', 'Eight'], ['9', 'Nine']]
			    },
			    displayField: 'clientName',
			    valueField: 'clientId',
			    //value: ['3', '4', '6'],
			    //allowBlank: false,
			    msgTarget: 'side',
			    fromTitle: 'Unsubscribed Clients',
			    toTitle: 'Subscribed Clients'
			}
		]*/
	},
	
	// end item selector implementation
	
	
	
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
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
		} ]
	} ]
});