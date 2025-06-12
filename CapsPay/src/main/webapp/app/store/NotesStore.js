Ext.define('CapsPay.store.NotesStore', {
    extend: 'Ext.data.Store',
    alias: 'store.notesstore',
    requires: ['CapsPay.model.common.Notes'],
    model: 'CapsPay.model.common.Notes',
    data: []
});
