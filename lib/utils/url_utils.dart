/// Utility functions for URL parsing and manipulation
class UrlUtils {
  /// Extracts video title from a URL or string
  /// Examples:
  ///   "https://example.com/video.mp4" -> "Video"
  ///   "https://example.com/my%20video.mp4?token=123" -> "My Video"
  ///   "https://example.com/folder/test-video.mkv" -> "Test Video"
  ///   "Www.1tamilmv.frl Sambavam A..." -> "Sambavam A"
  ///   "video.mp4" -> "Video"
  static String parseTitleFromUrl(String url) {
    try {
      String title = url.trim();
      
      // If it's not a URL, clean up any domain names from the start
      if (!title.startsWith('http')) {
        final parts = title.split(' ');
        
        // Remove words that look like domains (contain dots with TLDs)
        int cleanTitleStart = 0;
        for (int i = 0; i < parts.length; i++) {
          final word = parts[i].toLowerCase();
          
          // Check if word looks like a domain (has dot and ends with common TLDs)
          if (word.contains('.')) {
            // Check if it ends with a TLD
            final hasTld = word.endsWith('.com') || 
                          word.endsWith('.in') || 
                          word.endsWith('.frl') ||
                          word.endsWith('.org') || 
                          word.endsWith('.net') || 
                          word.endsWith('.tv') ||
                          word.endsWith('.co') ||
                          word.endsWith('.io') ||
                          word.endsWith('.xyz') ||
                          word.endsWith('.info') ||
                          word.endsWith('.biz') ||
                          word.endsWith('.ws') ||
                          RegExp(r'\.[a-z]{2,}$').hasMatch(word);
            
            if (hasTld) {
              cleanTitleStart = i + 1;
              continue; // This is a domain, skip it
            }
          }
          
          // If we reach a word without dots, we've found the clean title
          if (!word.contains('.')) {
            break;
          }
        }
        
        // Get the clean title
        if (cleanTitleStart > 0 && cleanTitleStart < parts.length) {
          title = parts.sublist(cleanTitleStart).join(' ').trim();
        } else if (cleanTitleStart == parts.length) {
          // All parts were domains, just return Video
          return 'Video';
        }
        
        return title.isEmpty ? 'Video' : title;
      }
      
      // Extract the last part of the path (filename)
      String fileName = title.split('/').last;
      
      // Remove query parameters
      fileName = fileName.split('?').first;
      
      // Remove fragment
      fileName = fileName.split('#').first;
      
      // Decode URL-encoded characters (%20 -> space, etc)
      fileName = Uri.decodeComponent(fileName);
      
      // Remove file extension
      if (fileName.contains('.') && fileName.lastIndexOf('.') > 0) {
        fileName = fileName.substring(0, fileName.lastIndexOf('.'));
      }
      
      // Replace hyphens and underscores with spaces for readability
      fileName = fileName.replaceAll(RegExp(r'[-_]+'), ' ').trim();
      
      // Remove extra spaces
      fileName = fileName.replaceAll(RegExp(r'\s+'), ' ').trim();
      
      // Capitalize first letter of each word
      fileName = fileName.split(' ').map((word) {
        if (word.isEmpty) return word;
        return word[0].toUpperCase() + word.substring(1).toLowerCase();
      }).join(' ');
      
      return fileName.isEmpty ? 'Video' : fileName;
    } catch (e) {
      return 'Video';
    }
  }

  /// Checks if a URL is valid
  static bool isValidUrl(String url) {
    try {
      Uri.parse(url);
      return url.startsWith('http://') || url.startsWith('https://');
    } catch (e) {
      return false;
    }
  }

  /// Gets file extension from URL
  static String getFileExtension(String url) {
    try {
      String fileName = url.split('/').last.split('?').first;
      if (fileName.contains('.')) {
        return fileName.substring(fileName.lastIndexOf('.'));
      }
    } catch (e) {
      // ignore
    }
    return '';
  }
}
