"""Host framing/display tests use a labelled protocol placeholder, not RTL."""
import json, struct, sys, tempfile, unittest
from pathlib import Path
HOST=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(HOST))
import g18_host
from g18_image import load_rgb_image,save_rgb_image,montage_rgb,rgb_interleaved
from g18_protocol import G18Link,RGBRunResult,TruncatedResponse,ProtocolError
from sim_endpoint import SimulatedFpga

SOURCE=bytes([17]*4096+[91]*4096+[233]*4096)

class RGBProtocol(unittest.TestCase):
    def test_planar_upload_and_fragmented_results(self):
        device=SimulatedFpga(fragment=True,send_boot=True)
        link=G18Link(device)
        link.upload_rgb(SOURCE)
        self.assertEqual(device.image_rgb,SOURCE)
        for mode in range(4):
            result=link.run_rgb(mode,3,300)
            self.assertEqual(result.software_image,bytes(255-v for v in SOURCE))
            self.assertEqual((result.mode,result.shift,result.threshold),(mode,3,300))
            self.assertEqual(result.local_mismatches(),0)
            self.assertEqual(result.local_channel_mismatches(),0)
        self.assertEqual(device.commands,[b'V',b'C',b'C',b'C',b'C'])

    def test_pixel_and_sample_mismatches_differ(self):
        sw=bytes(12288);hw=bytearray(sw)
        hw[10]=1;hw[4096+10]=2;hw[8192+25]=3
        r=RGBRunResult(0,128,4,1,2,3,2,3,0,sw,bytes(hw))
        self.assertEqual(r.local_mismatches(),2)
        self.assertEqual(r.local_channel_mismatches(),3)

    def test_invalid_length_and_truncation(self):
        with self.assertRaises(ValueError):G18Link(SimulatedFpga()).upload_rgb(bytes(4096))
        d=SimulatedFpga(truncate_after=4+4+36+100)
        link=G18Link(d);link.upload_rgb(SOURCE)
        with self.assertRaises(TruncatedResponse) as caught:link.run_rgb(0)
        self.assertEqual(caught.exception.expected,12288)
        self.assertEqual(caught.exception.received,100)

    def test_rgb_upload_does_not_change_legacy_framing(self):
        d=SimulatedFpga();link=G18Link(d)
        link.upload_rgb(SOURCE);link.upload(bytes([71]*4096))
        self.assertEqual(link.run(0).software_image,bytes([184]*4096))
        self.assertEqual(len(link.run_rgb(0).software_image),12288)

class RGBImages(unittest.TestCase):
    def test_roundtrip_and_plane_order(self):
        from PIL import Image
        with tempfile.TemporaryDirectory() as tmp:
            files=save_rgb_image(Path(tmp)/'colour',64,64,SOURCE)
            self.assertEqual(Image.open(files[-1]).getpixel((0,0)),(17,91,233))
            self.assertEqual(load_rgb_image(files[-1]),SOURCE)
            self.assertEqual(rgb_interleaved(64,64,SOURCE)[:6],bytes([17,91,233]*2))

    def test_resize_preserves_channels(self):
        from PIL import Image
        with tempfile.TemporaryDirectory() as tmp:
            p=Path(tmp)/'wide.png';Image.new('RGB',(128,128),(17,91,233)).save(p)
            self.assertEqual(load_rgb_image(p),SOURCE)

    def test_montage(self):
        w,h,data=montage_rgb([SOURCE]*3)
        self.assertEqual((w,h),(776,256))
        self.assertEqual(len(data),3*w*h)
        self.assertEqual((data[0],data[w*h],data[2*w*h]),(17,91,233))

    def test_cli_upload_once_for_three_filters(self):
        with tempfile.TemporaryDirectory() as tmp:
            self.assertEqual(g18_host.main(['--simulate','run','--color','rgb',
                                           '--mode','all','--out',tmp]),0)
            summary=json.loads((Path(tmp)/'results.json').read_text())
            self.assertEqual(summary['color'],'rgb')
            self.assertEqual(len(summary['runs']),3)
            self.assertTrue((Path(tmp)/'sobel_comparison.png').exists())

if __name__=='__main__':unittest.main()
