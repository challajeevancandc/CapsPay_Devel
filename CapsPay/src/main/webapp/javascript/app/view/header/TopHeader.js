/*
 * Top Header view of the application
 * @author svangara
 * */
Ext.define('CapsPay.view.header.TopHeader',{
	extend:'Ext.toolbar.Toolbar',
	requires:['Ext.toolbar.Toolbar','Ext.button.Button'],
	xtype:'app-topheader',
	controller:'headerctrl',
	items:[
	{
	    xtype: 'image',
	    src:'../CapsPay/resources/images/logo.png',
    	width:100,
    	height:25
	},
	{
		xtype:'tbfill'	
	},
	{
		xtype:'label',
		cls:'fieldLbl',
		text:'User : '
	},
	{
		xtype:'label',
		cls:'fieldLbl',
		text:Ext.util.Format.ellipsis('svangara',25,false)
	},
	{
		xtype:'tbspacer',
		width:'0.1%'
	   },
	{
		xtype:'button',
//		text:'Logoff',
		iconCls:'icon-logout',
		tooltip:'click to log off',
		listeners:{
			click:'onLogOffBtnClick'
		}
	},
	{
		xtype:'tbspacer',
		width:'0.1%'
	   },
	{
		xtype:'button',
//		text:'Help',
		iconCls:'icon-help',
		tooltip:'click to see user guide',
		listeners:{
			click:'onHelpBtnClick'
		}
	}
	]
	
});