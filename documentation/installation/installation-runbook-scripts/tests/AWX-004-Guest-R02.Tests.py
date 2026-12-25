# Synthetic guard fixtures only. Never run disk mutations.
from pathlib import Path
import copy, os, types, stat, unittest
from unittest.mock import patch
src=(Path(__file__).resolve().parent.parent / 'AWX-004-Guest-R02.sh').read_text().split("<<'PY'\n",1)[1].rsplit('\nPY\n',1)[0]
body=src.rsplit('\ntry:\n    main()',1)[0]
ns={}
exec(compile(body,'guest','exec'),ns)
root={'path':'/dev/sda','kname':'/dev/sda','type':'disk','size':80*2**30,'hctl':'5:0:0:0','ro':False,'maj:min':'8:0','mountpoints':[None],'children':[{'path':'/dev/sda2','type':'part','uuid':'11111111-1111-1111-1111-111111111111','maj:min':'8:2'}]}
db={'path':'/dev/sdb','kname':'/dev/sdb','type':'disk','size':100*2**30,'hctl':'5:0:0:3','ro':False,'maj:min':'8:16','mountpoints':[None]}
base={'root_path':'/dev/disk/by-path/acpi-MSFT1000:00-scsi-0:0:0:0'}
def topology(d,lun): return (f'/dev/disk/by-path/acpi-MSFT1000:00-scsi-0:0:0:{lun}',d['hctl'])
def fake_stat(path):
    minor={'/dev/sda':0,'/dev/sda2':2,'/dev/sdb':16,'/dev/sdb1':17}[str(path)]
    return types.SimpleNamespace(st_mode=stat.S_IFBLK,st_rdev=os.makedev(8,minor))
class Guards(unittest.TestCase):
    def setUp(self):
        self.orig=ns.copy()
        ns['topology']=topology
        ns['signatures']=lambda path:[]
        self.h=patch.object(Path,'iterdir',lambda p:iter(()));self.h.start()
        self.s=patch.object(os,'stat',fake_stat);self.s.start()
    def tearDown(self):
        self.s.stop();self.h.stop();ns.update(self.orig)
    def test_new_100_GiB_disk(self):
        d,path,h=ns['candidate']([root,db],root,base,100*2**30,3)
        self.assertEqual(d['path'],'/dev/sdb');ns['empty_disk'](d)
    def test_reject_40_GiB_disk(self):
        with self.assertRaises(RuntimeError):ns['candidate']([root,db],root,base,40*2**30,3)
    def test_reject_no_new_disk(self):
        with self.assertRaises(RuntimeError):ns['candidate']([root],root,base,100*2**30,3)
    def test_reject_third_disk(self):
        with self.assertRaises(RuntimeError):ns['candidate']([root,db,copy.deepcopy(db)],root,base,100*2**30,3)
    def test_reject_wrong_controller(self):
        d=dict(db,hctl='6:0:0:3')
        with self.assertRaises(RuntimeError):ns['candidate']([root,d],root,base,100*2**30,3)
    def test_reject_mounted_disk(self):
        with self.assertRaises(RuntimeError):ns['empty_disk'](dict(db,mountpoints=['/mnt']))
    def test_reject_nonblank_disk(self):
        ns['signatures']=lambda path:[{'type':'gpt'}]
        with self.assertRaises(RuntimeError):ns['empty_disk'](db)
    def test_reject_partitioned_disk(self):
        with self.assertRaises(RuntimeError):ns['empty_disk'](dict(db,children=[{}]))
    def test_reject_wrong_major_minor(self):
        with self.assertRaises(RuntimeError):ns['empty_disk'](dict(db,**{'maj:min':'8:32'}))
    def test_partition_and_uuid_guard(self):
        p={'type':'part','path':'/dev/sdb1','kname':'/dev/sdb1','size':db['size']-2**20,'partlabel':ns['LABEL'],'parttype':ns['LINUX_TYPE'],'partuuid':'22222222-2222-2222-2222-222222222222','ro':False,'mountpoints':[None],'maj:min':'8:17'}
        d=dict(db,pttype='gpt',children=[p])
        got,_=ns['partition'](d,{})
        self.assertEqual(got['partuuid'],p['partuuid'])
        with self.assertRaises(RuntimeError):ns['partition'](d,{'partuuid':'33333333-3333-3333-3333-333333333333'})
    def test_reject_target_swap(self):
        ns['run']=lambda *a:'/dev/sdb1 partition'
        with self.assertRaises(RuntimeError):ns['swap_guard']('/dev/sda2')
    def test_no_swap(self):
        ns['run']=lambda *a:''
        ns['swap_guard']('/dev/sda2')
    def test_swap_exact_columns_and_root_file(self):
        def run(*a):
            if a[0] == 'swapon':
                self.assertEqual(a, ('swapon','--show=NAME,TYPE','--noheadings','--raw'))
                return '/swap.img file'
            self.assertEqual(a, ('findmnt','-n','-o','SOURCE','--target','/swap.img'))
            return '/dev/sda2'
        ns['run']=run
        with patch.object(Path,'lstat',lambda p:types.SimpleNamespace(st_mode=stat.S_IFREG)):
            ns['swap_guard']('/dev/sda2')
    def test_swap_not_on_root(self):
        ns['run']=lambda *a:'/swap.img file' if a[0]=='swapon' else '/dev/sdb1'
        with patch.object(Path,'lstat',lambda p:types.SimpleNamespace(st_mode=stat.S_IFREG)):
            with self.assertRaises(RuntimeError):ns['swap_guard']('/dev/sda2')
    def test_swap_symlink(self):
        ns['run']=lambda *a:'/swap.img file'
        with patch.object(Path,'lstat',lambda p:types.SimpleNamespace(st_mode=stat.S_IFLNK)):
            with self.assertRaises(RuntimeError):ns['swap_guard']('/dev/sda2')
    def test_multiple_swap_sources(self):
        ns['run']=lambda *a:'/swap.img file\n/dev/sdb1 partition'
        with self.assertRaises(RuntimeError):ns['swap_guard']('/dev/sda2')
    def test_swap_unexpected_columns(self):
        ns['run']=lambda *a:'/swap.img file 4G 0B -2 example'
        with self.assertRaises(RuntimeError):ns['swap_guard']('/dev/sda2')
    def test_swap_probe_failure(self):
        def fail(*a):raise RuntimeError('probe failed')
        ns['run']=fail
        with self.assertRaises(RuntimeError):ns['swap_guard']('/dev/sda2')
    def test_root_identity(self):
        ns['run']=lambda *a: {'SOURCE':'/dev/sda2','UUID':root['children'][0]['uuid'],'FSTYPE':'ext4','OPTIONS':'rw,relatime'}[a[3]]
        r,u,source=ns['root_identity']([root,db],80*2**30)
        self.assertEqual(r['path'],'/dev/sda')
        with self.assertRaises(RuntimeError):ns['root_identity']([db],80*2**30)

unittest.main(verbosity=2)
