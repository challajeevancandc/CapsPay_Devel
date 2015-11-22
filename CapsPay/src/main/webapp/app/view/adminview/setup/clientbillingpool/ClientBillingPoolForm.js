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
{
	xtype : 'form',
	border : false,
	reference : 'clientBillingPool',
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'ClientBillingPool Id',
		hidden : true,
		labelWidth : 180,
		reference : 'clientBillingPoolId',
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
	}
	]},
	///item selector implementation
	
	
	{
		xtype : 'form',
		border : false,
		reference : 'billingPoolClientSubscriber',
		items : [{
    		xtype : 'customtextfield',
    		fieldLabel : 'ClientBillingPool Id',
    		name : 'clientBillingPoolId',
    		hidden : true
    	}, {
    		xtype : 'customtextfield',
    		fieldLabel : 'UpdateCount',
    		hidden : true,
    		name : 'updateCount'
    	},{       
    		xtype : 'container',
    		border : false,
    	   // title: 'ItemSelector Test',
            maxWidth: 930,
           // bodyPadding: 10,
            height: 180,
            layout: 'fit',
            
            items:[{
                xtype: 'itemselector',
                submitValue : false,
                id : 'billingPoolClient-itemSelector',
                reference : 'billingPoolClientItemSelectorField',
                border : false,
                anchor: '100%',
                buttons: ['add', 'remove'],
                store :{
                	model : 'CapsPay.model.client.Clients',
        			autoLoad : false,
        			autoDestroy : true,
        			proxy : {
        				type : 'ajax',
        				url : 'clientsController/getBillingPoolClientItemSelectorList',
        				reader : {
        					type : 'json',
        					rootProperty : ''
        				}
        			}
    		    },
                displayField: 'clientName',
                valueField: 'clientId',
                name : 'clientId',
                //allowBlank: false,
                msgTarget: 'side',
                fromTitle: 'Subscribed Clients',
                toTitle: 'Unsubscribed Clients'
            }
            ]
    	}
	]},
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