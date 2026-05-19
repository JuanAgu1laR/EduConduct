from PIL import Image, ImageDraw

img = Image.open('assets/logo.png').convert("RGBA")
width, height = img.size
crop_size = 460  # The icon in the 1024 mockup is usually around 512. Let's use 460 to be safe
left = (width - crop_size) // 2
top = (height - crop_size) // 2
right = (width + crop_size) // 2
bottom = (height + crop_size) // 2

cropped = img.crop((left, top, right, bottom))

# Mask it to a circle to avoid any rounded corners of the mockup background
mask = Image.new('L', (crop_size, crop_size), 0)
draw = ImageDraw.Draw(mask)
draw.ellipse((10, 10, crop_size-10, crop_size-10), fill=255)

result = Image.new('RGBA', (crop_size, crop_size), (0, 0, 0, 0))
result.paste(cropped, (0, 0), mask)

# Paste over a solid dark purple background to make it a nice square for the launcher
bg = Image.new('RGBA', (crop_size, crop_size), (18, 5, 36, 255)) # Dark purple
bg.paste(result, (0, 0), result)

bg.save('assets/logo.png')
