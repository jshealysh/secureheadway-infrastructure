# AWX local qualification R16 — screen-by-screen documentation

Approved customer documentation correction. AWX 24.6.1 form definitions were independently inspected at tag `24.6.1` in the upstream ansible/awx repository. The smoke-job guide now follows the actual main project form and Type Details, EE Details and Add form, static inventory form, inventory-scoped host form and post-save availability switch, job template fields/Options plus Schedules and Survey tabs, personal read-scope token form and Token information dialog, launch and token cleanup. Default is the recommended fresh-install organization; alternative authorized organizations and dedicated object names remain supported. Project Base Path is read-only; the installed local playbook directory remains unchanged.

## Source verification

The following tagged source components establish the field labels and form order (additional supporting navigation, list, detail, token and survey controls were checked):

- `awx/ui/src/screens/Project/shared/ProjectForm.js` — Git blob `88d8732eabf05fa7948ec908b10144dec11a8e07`
- `awx/ui/src/screens/Project/shared/ProjectSubForms/ManualSubForm.js` — Git blob `e1400664b77bc659e914362be5cae6b8560bbc00`
- `awx/ui/src/screens/ExecutionEnvironment/shared/ExecutionEnvironmentForm.js` — Git blob `459421db723d127f08dcedcc2600883fe3385d59`
- `awx/ui/src/screens/Inventory/shared/InventoryForm.js` — Git blob `49c91fa73b3e1f08f23ef78d5fb565b841966409`
- `awx/ui/src/components/HostForm/HostForm.js` — Git blob `06e96c3f7f5a60201cbc5529e2aff3de4bc084ab`
- `awx/ui/src/screens/Template/shared/JobTemplateForm.js` — Git blob `dcdfd0d956953ebb127b9557e3f7332dd65b0a7f`
- `awx/ui/src/screens/User/shared/UserTokenForm.js` — Git blob `109352934bd79d690619b2b635044689cae9d89f`
- `awx/ui/src/components/Lookup/OrganizationLookup.js` — Git blob `f3d7c1f1f4f641f31c1316c5ac83c9f5099d4534`
- `awx/ui/src/components/Lookup/ExecutionEnvironmentLookup.js` — Git blob `42767dcd858bc0aab5175ab66b1c1ac42dc2ddea`
- `awx/ui/src/components/Lookup/InstanceGroupsLookup.js` — Git blob `848d54bcfd92a53f963adc7192e04c03cc5008af`
- `awx/ui/src/components/VerbositySelectField/VerbositySelectField.js` — Git blob `42399cdef0e2fcc531dcbb1811c8f60de61f5165`
- `awx/main/models/execution_environments.py` — Git blob `137533d0f43d42fc89f2bbbdc3cb52467cd2eac8`
- `awx/ui/src/screens/Inventory/InventoryHostAdd/InventoryHostAdd.js` — Git blob `dd5f61fa2e1d9208158288debd92a9fb0beec20e`
- `awx/ui/src/components/HostToggle/HostToggle.js` — Git blob `0a5f0edc9a932fffd2db7a6801e5bc6c9221e4de`
- `awx/ui/src/screens/User/UserTokens/UserTokens.js` — Git blob `d6718000e7c11013742a5935c0272e139935ce7e`
- `awx/ui/src/screens/Template/Survey/SurveyToolbar.js` — Git blob `246befb204facff18a8efd89027c02aea569de00`
- `awx/ui/src/routeConfig.js` — Git blob `f96fec5c8468188626eb701d625144c1365650f7`

R16 is documentation-only. The unchanged AWX-010 launcher command, required digest, exact host variables, smoke playbook, actual-job evidence collection and verification criteria, credential restrictions, token scope, closure and recovery controls remain in place. No prior native evidence is invalidated. Independent demonstration of the live UI and native execution is still pending; the form review used the upstream versioned source rather than a session on the customer's controller.

Continue from the updated guide at AWX-010; no reinstallation or repeat of completed AWX-001–009 is required.

