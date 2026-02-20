from PIL import Image
import os
import glob

# Find the image file
image_files = glob.glob(os.path.join(os.getcwd(), '*.png'))
img_path = None
for f in image_files:
    if '开发' in f or '打' in f:
        img_path = f
        break

if not img_path:
    print("Cannot find image file")
    exit(1)

print(f"Processing image: {img_path}")

# Open image
img = Image.open(img_path)
print(f"Original size: {img.width} x {img.height}")

# Convert to RGBA
if img.mode != 'RGBA':
    img = img.convert('RGBA')

# Find image bounds
pixels = img.load()
min_x = img.width
min_y = img.height
max_x = 0
max_y = 0

for y in range(img.height):
    for x in range(img.width):
        r, g, b, a = pixels[x, y]
        # Check if not white and not transparent
        if (r < 250 or g < 250 or b < 250) and a > 50:
            if x < min_x:
                min_x = x
            if y < min_y:
                min_y = y
            if x > max_x:
                max_x = x
            if y > max_y:
                max_y = y

# Add margin
margin = 20
min_x = max(0, min_x - margin)
min_y = max(0, min_y - margin)
max_x = min(img.width - 1, max_x + margin)
max_y = min(img.height - 1, max_y + margin)

crop_width = max_x - min_x + 1
crop_height = max_y - min_y + 1

print(f"Crop area: X={min_x}, Y={min_y}, Width={crop_width}, Height={crop_height}")

# Crop image
cropped_img = img.crop((min_x, min_y, max_x + 1, max_y + 1))

# Save cropped image
cropped_path = os.path.join(os.getcwd(), 'cropped_icon.png')
cropped_img.save(cropped_path, 'PNG')
print(f"Cropped image saved: {cropped_path}")

# Generate icons
sizes = [48, 72, 96, 144, 192]
size_names = ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']

print("Generating different sizes...")

for i, size in enumerate(sizes):
    size_name = size_names[i]
    
    # Calculate scale
    max_dim = max(crop_width, crop_height)
    scale = size / max_dim
    target_width = int(crop_width * scale)
    target_height = int(crop_height * scale)
    
    # Resize
    resized = cropped_img.resize((target_width, target_height), Image.Resampling.LANCZOS)
    
    # Create square canvas
    icon = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    
    # Calculate position
    offset_x = (size - target_width) // 2
    offset_y = (size - target_height) // 2
    
    # Paste
    icon.paste(resized, (offset_x, offset_y))
    
    # Save to Android resource directory
    android_path = os.path.join(
        os.getcwd(),
        'android', 'app', 'src', 'main', 'res',
        f'mipmap-{size_name}',
        'ic_launcher.png'
    )
    icon.save(android_path, 'PNG')
    print(f"Generated: {size_name} ({size} x {size})")

print("Done! Now run flutter run to install to phone.")
