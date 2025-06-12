Ext.define('CapsPay.view.common.noteschatpanel.NotesChatPanelController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.noteschatpanel',

    // onSpecialKey: function (field, e) {
    //     if (e.getKey() === e.ENTER && !e.shiftKey) {
    //         e.stopEvent();
    //         this.sendMessage();
    //     }
    // },
    //
    // onSendClick: function () {
    //     this.sendMessage();
    // },

    // sendMessage: function (parentKey) {
    //     var me = this;
    //     var view = me.getView();
    //     var input = me.lookupReference('chatInput');
    //     var message = input.getValue().trim();
    //     if (!message) return;
    //     var now = new Date();
    //     var store = me.lookupReference('chatView').getStore();
    //     if (parentKey === undefined || parentKey === null) {
    //         //parentKey = view.parentKey;
    //         store.add({
    //             textId: null,
    //             parentTable: 'TCH',
    //             parentKey: parentKey || null,
    //             updateDatetime: Ext.Date.format(now, 'Y-m-d H:i:s'),
    //             note: Ext.String.htmlEncode(message),
    //             isShowOnInvoice: 0,
    //             deleted: 0,
    //             updateCount: 0,
    //             updateUser: Helper.getLoginUserId(),
    //             userId: Helper.getLoginData().userId
    //         });
    //         input.setValue('');
    //         Ext.defer(function () {
    //             var scrollable = me.lookupReference('chatView').getScrollable();
    //             if (scrollable) {
    //                 scrollable.scrollTo(null, 99999);
    //             }
    //         }, 100, this);
    //     } else {
    //         var paramsObject = {
    //             textId: null,
    //             parentTable: 'TCH',
    //             parentKey: parentKey,
    //             updateDatetime: Ext.Date.format(now, 'Y-m-d H:i:s'),
    //             note: Ext.String.htmlEncode(message),
    //             isShowOnInvoice: 0,
    //             deleted: 0,
    //             updateCount: 0,
    //             updateUser: Helper.getLoginUserId(),
    //             userId: Helper.getLoginData().userId
    //         };
    //         Ext.Ajax.request({
    //             url: 'noteController/saveOrUpdateNote',
    //             method: 'POST',
    //             jsonData: paramsObject,
    //             headers: {
    //                 'Content-Type': 'application/json'
    //             },
    //             success: function (response) {
    //                 //var data = Ext.decode(response.responseText);
    //                 if (response.status === 200) {
    //                     //store.add({data});
    //                     me.onNotesRefreshClick();
    //                 } else {
    //                     Ext.Msg.alert('Error', obj.msg || 'Failed to save notes.');
    //                 }
    //             },
    //             failure: function (response) {
    //                 Ext.Msg.alert('Error', response.responseText || 'Failed to save notes.');
    //             }
    //         });
    //     }
    // },
    //
    // getMessages: function () {
    //     var me = this;
    //     var store = me.lookupReference('chatView').getStore();
    //     return store.getData().items.map(function (record) {
    //         return {
    //             textId: record.get('textId') || null,
    //             parentTable: 'TCH',
    //             parentKey: record.get('parentKey'),
    //             updateDatetime: record.get('updateDatetime'),
    //             note: record.get('note'),
    //             isShowOnInvoice: 0,
    //             deleted: 0,
    //             updateCount: record.get('updateCount') || 0,
    //             updateUser: record.get('updateUser') || Helper.getLoginUserId(),
    //             userId: record.get('userId') || Helper.getLoginData().userId
    //         };
    //     });
    // },
    //
    // onNotesRefreshClick: function () {
    //     var me = this;
    //     var view = me.getView();
    //     if (!(view.parentKey === undefined || view.parentKey === null)) {
    //         var store = view.lookupReference('chatView').getStore();
    //         var paramsObject = {
    //             parentTable: 'TCH',
    //             parentKey: view.parentKey
    //         };
    //         Ext.Ajax.request({
    //             url: 'noteController/getNoteList',
    //             method: 'GET',
    //             params: paramsObject,
    //             headers: {
    //                 'Content-Type': 'application/json'
    //             },
    //             success: function (response) {
    //                 var data = Ext.decode(response.responseText);
    //                 if (data) {
    //                     // Sort ascending by updateDatetime
    //                     data.sort(function (a, b) {
    //                         return new Date(a.updateDatetime) - new Date(b.updateDatetime);
    //                     });
    //                     store.loadData(data, false);
    //                     me.lookupReference('chatInput').setValue('');
    //                     Ext.defer(function () {
    //                         var scrollable = me.lookupReference('chatView').getScrollable();
    //                         if (scrollable) {
    //                             scrollable.scrollTo(null, 99999);
    //                         }
    //                     }, 100, this);
    //                 } else {
    //                     Ext.Msg.alert('Error', obj.msg || 'Failed to refresh notes.');
    //                 }
    //             },
    //             failure: function (response) {
    //                 Ext.Msg.alert('Error', response.responseText || 'Failed to refresh notes.');
    //             }
    //         });
    //     }
    // }
});